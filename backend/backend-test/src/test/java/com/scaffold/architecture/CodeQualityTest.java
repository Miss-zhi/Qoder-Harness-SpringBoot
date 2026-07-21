/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.architecture;

import com.scaffold.domain.common.BaseEntity;
import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.lang.ArchRule;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noFields;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noMethods;

/**
 * 代码质量架构测试 — Harness Engineering 质量约束。
 *
 * <p>用 ArchUnit 强制检查代码质量和安全规范，违反将在 mvn verify 中失败。
 */
class CodeQualityTest {

    private static JavaClasses importedClasses;

    @BeforeAll
    static void setup() {
        importedClasses = new ClassFileImporter()
                .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
                .importPackages("com.scaffold");
    }

    // 禁止直接使用 System.out / System.err
    @Test
    void no_sysout_syserr() {
        ArchRule rule = noClasses()
                .should().accessClassesThat()
                .haveFullyQualifiedName("java.io.PrintStream")
                .because("禁止 System.out / System.err，使用 SLF4J。See: .qoder/rules/java-api-logging.mdc");
        rule.check(importedClasses);
    }

    // 禁止硬编码密码和密钥
    @Test
    void no_hardcoded_secrets() {
        ArchRule rule = noFields()
                .should().haveNameMatching(".*(?i)(password|secret|apikey|token).*")
                .andShould().beFinal()
                .andShould().haveRawType(String.class)
                .because("禁止硬编码密码/密钥，从配置读取。See: .qoder/rules/code-security-basics.mdc");
        rule.check(importedClasses);
    }

    // Entity 必须继承 BaseEntity
    @Test
    void entities_must_extend_base_entity() {
        ArchRule rule = classes()
                .that().haveSimpleNameEndingWith("Entity")
                .and().doNotHaveSimpleName("BaseEntity")
                .should().beAssignableTo(BaseEntity.class)
                .because("Entity 必须继承 BaseEntity。See: .qoder/rules/java-domain-layer.mdc");
        rule.check(importedClasses);
    }

    // Controller 必须以 Controller 结尾
    @Test
    void controllers_must_be_annotated() {
        ArchRule rule = classes()
                .that().areAnnotatedWith(org.springframework.web.bind.annotation.RestController.class)
                .or().areAnnotatedWith(org.springframework.stereotype.Controller.class)
                .should().haveSimpleNameEndingWith("Controller")
                .because("REST Controller 类名必须以 Controller 结尾。See: .qoder/rules/java-naming.mdc");
        rule.check(importedClasses);
    }

    // Service 方法不能返回 Web 层对象
    @Test
    void service_should_not_return_web_objects() {
        ArchRule rule = noMethods()
                .that().areDeclaredInClassesThat().resideInAPackage("..service..")
                .should().haveRawReturnType(jakarta.servlet.http.HttpServletRequest.class)
                .orShould().haveRawReturnType(jakarta.servlet.http.HttpServletResponse.class)
                .because("Service 方法不能返回 Web 层对象。See: .qoder/rules/java-service-layer.mdc");
        rule.check(importedClasses);
    }
}