/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.architecture;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.lang.ArchRule;
import com.tngtech.archunit.library.dependencies.SlicesRuleDefinition;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noFields;

/**
 * 架构分层规则测试 — Harness Engineering 约束层核心。
 *
 * <p>强制验证 API -> Service -> Domain 的单向依赖方向。
 * 任何违反都会在 mvn verify 中自动失败，无论代码是人写的还是 AI 写的。
 */
class LayerDependencyTest {

    private static JavaClasses classes;

    @BeforeAll
    static void setup() {
        classes = new ClassFileImporter()
                .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
                .importPackages("com.scaffold");
    }

    // 规则 1：Domain 层不依赖任何上层
    @Test
    void domain_should_not_depend_on_service_or_web() {
        ArchRule rule = noClasses()
                .that().resideInAPackage("..domain..")
                .should().accessClassesThat().resideInAnyPackage("..service..", "..controller..", "..api..")
                .because("Domain 层不能依赖 Service/API 层。See: .qoder/rules/java-layer-dependency.mdc");
        rule.check(classes);
    }

    // 规则 2：Controller 不能直接访问 Mapper
    @Test
    void web_should_not_directly_access_domain() {
        ArchRule rule = noClasses()
                .that().resideInAPackage("..controller..")
                .should().accessClassesThat().resideInAPackage("..mapper..")
                .because("Controller 不能直接注入 Mapper，须经 Service 中转。See: .qoder/rules/java-layer-dependency.mdc");
        rule.check(classes);
    }

    // 规则 3：Service 层不依赖 API 层
    @Test
    void service_should_not_depend_on_web() {
        ArchRule rule = noClasses()
                .that().resideInAPackage("..service..")
                .should().accessClassesThat().resideInAnyPackage("..controller..", "..api..")
                .because("Service 层不能依赖 API 层。See: .qoder/rules/java-service-layer.mdc");
        rule.check(classes);
    }

    // 规则 4：禁止字段级 @Autowired（强制构造器注入）
    @Test
    void no_field_level_autowired() {
        ArchRule rule = noFields()
                .should().beAnnotatedWith(org.springframework.beans.factory.annotation.Autowired.class)
                .because("禁止字段级 @Autowired，使用构造器注入。See: .qoder/rules/java-naming.mdc");
        rule.check(classes);
    }

    // 规则 5：禁止包级别循环依赖
    @Test
    void no_circular_dependencies() {
        SlicesRuleDefinition.slices()
                .matching("com.scaffold.(*)..")
                .should().beFreeOfCycles()
                .because("检测到包级别循环依赖。See: .qoder/rules/java-layer-dependency.mdc")
                .check(classes);
    }
}