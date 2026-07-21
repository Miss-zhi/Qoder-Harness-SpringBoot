/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.business.test;

import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import javax.sql.DataSource;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.assertEquals;

@SpringBootTest
@ActiveProfiles("test")
public abstract class AbstractBusinessIT {

    @Autowired
    private DataSource dataSource;
    private JdbcTemplate jdbcTemplate;

    @BeforeEach
    void cleanDatabase() {
        jdbcTemplate = new JdbcTemplate(dataSource);
    }

    protected void runSetup(String scenario) {
        String sql = readSql("testcases/" + scenario + "/setup.sql");
        executeStatements(sql);
    }

    protected void runVerify(String scenario) {
        String sql = readSql("testcases/" + scenario + "/verify.sql");
        List<VerifyResult> results = executeVerify(sql);
        for (VerifyResult r : results) {
            assertEquals(r.expected(), r.actual(), "检查点失败: " + r.checkPoint());
        }
    }

    private String readSql(String path) {
        try {
            ClassPathResource resource = new ClassPathResource(path);
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(resource.getInputStream(), StandardCharsets.UTF_8))) {
                return reader.lines().collect(Collectors.joining("\n"));
            }
        } catch (Exception e) {
            throw new RuntimeException("读取 SQL 文件失败: " + path, e);
        }
    }

    private void executeStatements(String sql) {
        for (String stmt : splitStatements(sql)) {
            if (!stmt.trim().isEmpty()) jdbcTemplate.execute(stmt.trim());
        }
    }

    private List<VerifyResult> executeVerify(String sql) {
        List<VerifyResult> results = new ArrayList<>();
        for (String stmt : splitStatements(sql)) {
            String trimmed = stmt.trim();
            if (trimmed.isEmpty()) continue;
            for (Map<String, Object> row : jdbcTemplate.queryForList(trimmed)) {
                results.add(new VerifyResult(
                    String.valueOf(row.get("check_point")),
                    String.valueOf(row.get("actual")),
                    String.valueOf(row.get("expected"))
                ));
            }
        }
        return results;
    }

    private String[] splitStatements(String sql) {
        return sql.lines()
                .filter(line -> !line.trim().startsWith("--"))
                .collect(Collectors.joining("\n")).split(";");
    }

    public record VerifyResult(String checkPoint, String actual, String expected) {}
}