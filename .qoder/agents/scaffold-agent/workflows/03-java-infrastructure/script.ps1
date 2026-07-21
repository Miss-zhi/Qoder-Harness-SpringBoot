# ============================================================
# Step 3：生成 Java 基础设施 + ArchUnit 架构测试（机器强制层 L2）
# 变量来源：run.ps1 已 dot-source vars.ps1
# ============================================================

$g = $groupId
$pn = $projectName
$d = $displayName
$pkg = $packagePath
$db = $dbName
$du = $dbUsername
$dp = $dbPassword

# 版权头（单一日期，来自 vars.ps1，符合 copyright-header.mdc）
$copyright = $copyrightJava

# ====== 1. 启动类 ======
$content = @"
${copyright}
package ${g}.api;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;

@SpringBootApplication
@ComponentScan(basePackages = {"${g}.api", "${g}.business", "${g}.domain"})
@MapperScan("${g}.domain.mapper")
public class ${pn}Application {

    public static void main(String[] args) {
        SpringApplication.run(${pn}Application.class, args);
    }
}
"@
Write-Utf8 -Path "$targetDir\backend\api\src\main\java\$pkg\api\${pn}Application.java" -Content $content
Write-Host "  ✓ ${pn}Application.java"

# ====== 2. ApiResponse.java（magic number 已常量化）======
$content = @"
${copyright}
package ${g}.api.common;

public class ApiResponse<T> {

    private static final int CODE_SUCCESS = 200;

    private int code;
    private String message;
    private T data;

    private ApiResponse() {}

    public ApiResponse(int code, String message, T data) {
        this.code = code;
        this.message = message;
        this.data = data;
    }

    public static <T> ApiResponse<T> success(T data) {
        return new ApiResponse<>(CODE_SUCCESS, "success", data);
    }

    public static <T> ApiResponse<T> success() {
        return new ApiResponse<>(CODE_SUCCESS, "success", null);
    }

    public static <T> ApiResponse<T> error(int code, String message) {
        return new ApiResponse<>(code, message, null);
    }

    public int getCode() { return code; }
    public String getMessage() { return message; }
    public T getData() { return data; }
}
"@
Write-Utf8 -Path "$targetDir\backend\api\src\main\java\$pkg\api\common\ApiResponse.java" -Content $content
Write-Host "  ✓ ApiResponse.java"

# ====== 3. ApiRequestException.java（magic number 已常量化）======
$content = @"
${copyright}
package ${g}.api.common;

public class ApiRequestException extends RuntimeException {

    private static final int CODE_BAD_REQUEST = 400;

    private final int code;

    public ApiRequestException(String message) {
        super(message);
        this.code = CODE_BAD_REQUEST;
    }

    public ApiRequestException(int code, String message) {
        super(message);
        this.code = code;
    }

    public int getCode() { return code; }
}
"@
Write-Utf8 -Path "$targetDir\backend\api\src\main\java\$pkg\api\common\ApiRequestException.java" -Content $content
Write-Host "  ✓ ApiRequestException.java"

# ====== 4. GlobalExceptionHandler.java（用 HttpStatus.value() 替代魔数）======
$content = @"
${copyright}
package ${g}.api.common;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(IllegalArgumentException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> handleIllegalArgument(IllegalArgumentException e) {
        return ApiResponse.error(HttpStatus.BAD_REQUEST.value(), e.getMessage());
    }

    @ExceptionHandler(ApiRequestException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> handleApiRequest(ApiRequestException e) {
        return ApiResponse.error(e.getCode(), e.getMessage());
    }

    @ExceptionHandler(RuntimeException.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ApiResponse<Void> handleRuntime(RuntimeException e) {
        return ApiResponse.error(HttpStatus.INTERNAL_SERVER_ERROR.value(), e.getMessage());
    }
}
"@
Write-Utf8 -Path "$targetDir\backend\api\src\main\java\$pkg\api\common\GlobalExceptionHandler.java" -Content $content
Write-Host "  ✓ GlobalExceptionHandler.java"

# ====== 5. BaseEntity.java ======
$content = @"
${copyright}
package ${g}.domain.common;

public abstract class BaseEntity {

    private Long id;
    private Long createdAt;
    private Long updatedAt;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Long getCreatedAt() { return createdAt; }
    public void setCreatedAt(Long createdAt) { this.createdAt = createdAt; }
    public Long getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Long updatedAt) { this.updatedAt = updatedAt; }
}
"@
Write-Utf8 -Path "$targetDir\backend\domain\src\main\java\$pkg\domain\common\BaseEntity.java" -Content $content
Write-Host "  ✓ BaseEntity.java"

# ====== 6. PageQuery.java（magic number 已常量化）======
$content = @"
${copyright}
package ${g}.domain.common;

public class PageQuery {

    private static final int DEFAULT_PAGE_SIZE = 20;

    private int pageNo = 1;
    private int pageSize = DEFAULT_PAGE_SIZE;

    public PageQuery() {}
    public PageQuery(int pageNo, int pageSize) {
        this.pageNo = pageNo;
        this.pageSize = pageSize;
    }

    public int getPageNo() { return pageNo; }
    public void setPageNo(int pageNo) { this.pageNo = pageNo; }
    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }
    public int getOffset() { return (pageNo - 1) * pageSize; }
}
"@
Write-Utf8 -Path "$targetDir\backend\domain\src\main\java\$pkg\domain\common\PageQuery.java" -Content $content
Write-Host "  ✓ PageQuery.java"

# ====== 7. PageResult.java ======
$content = @"
${copyright}
package ${g}.domain.common;

import java.util.List;

public class PageResult<T> {

    private List<T> list;
    private long total;
    private int pageNo;
    private int pageSize;

    public PageResult() {}
    public PageResult(List<T> list, long total, int pageNo, int pageSize) {
        this.list = list; this.total = total; this.pageNo = pageNo; this.pageSize = pageSize;
    }

    public List<T> getList() { return list; }
    public void setList(List<T> list) { this.list = list; }
    public long getTotal() { return total; }
    public void setTotal(long total) { this.total = total; }
    public int getPageNo() { return pageNo; }
    public void setPageNo(int pageNo) { this.pageNo = pageNo; }
    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }
    public int getTotalPages() { return pageSize == 0 ? 0 : (int) Math.ceil((double) total / pageSize); }
}
"@
Write-Utf8 -Path "$targetDir\backend\domain\src\main\java\$pkg\domain\common\PageResult.java" -Content $content
Write-Host "  ✓ PageResult.java"

# ====== 8. Result.java（magic number 已常量化）======
$content = @"
${copyright}
package ${g}.framework;

public class Result<T> {

    private static final int CODE_SUCCESS = 200;
    private static final int CODE_ERROR = 500;

    private int code;
    private String message;
    private T data;

    private Result() {}
    private Result(int code, String message, T data) {
        this.code = code; this.message = message; this.data = data;
    }

    public static <T> Result<T> success(T data) { return new Result<>(CODE_SUCCESS, "success", data); }
    public static <T> Result<T> success() { return new Result<>(CODE_SUCCESS, "success", null); }
    public static <T> Result<T> error(int code, String message) { return new Result<>(code, message, null); }
    public static <T> Result<T> error(String message) { return new Result<>(CODE_ERROR, message, null); }

    public int getCode() { return code; }
    public String getMessage() { return message; }
    public T getData() { return data; }
}
"@
Write-Utf8 -Path "$targetDir\backend\framework\src\main\java\$pkg\framework\Result.java" -Content $content
Write-Host "  ✓ Result.java"

# ====== 9. Tuple2.java ======
$content = @"
${copyright}
package ${g}.framework.truple;

import java.util.Objects;

public class Tuple2<T1, T2> {

    private final T1 item1;
    private final T2 item2;

    public Tuple2(T1 item1, T2 item2) { this.item1 = item1; this.item2 = item2; }
    public static <T1, T2> Tuple2<T1, T2> of(T1 item1, T2 item2) { return new Tuple2<>(item1, item2); }
    public T1 get1() { return item1; }
    public T2 get2() { return item2; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Tuple2)) return false;
        Tuple2<?,?> other = (Tuple2<?,?>) o;
        return Objects.equals(this.item1, other.item1) && Objects.equals(this.item2, other.item2);
    }

    @Override
    public int hashCode() { return Objects.hash(item1, item2); }

    @Override
    public String toString() { return "Tuple2(" + item1 + ", " + item2 + ")"; }
}
"@
Write-Utf8 -Path "$targetDir\backend\framework\src\main\java\$pkg\framework\truple\Tuple2.java" -Content $content
Write-Host "  ✓ Tuple2.java"

# ====== 10. AbstractBusinessIT.java ======
$content = @"
${copyright}
package ${g}.business.test;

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
"@
Write-Utf8 -Path "$targetDir\backend\business-test\src\test\java\$pkg\business\test\AbstractBusinessIT.java" -Content $content
Write-Host "  ✓ AbstractBusinessIT.java"

# ====== 11. business-test application.yml ======
$content = @"
$copyrightHash

spring:
  datasource:
    url: jdbc:mysql://localhost:3306/${db}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
    username: ${du}
    password: ${dp}
    driver-class-name: com.mysql.cj.jdbc.Driver

mybatis:
  configuration:
    map-underscore-to-camel-case: true
"@
Write-Utf8 -Path "$targetDir\backend\business-test\src\test\resources\application.yml" -Content $content
Write-Host "  ✓ business-test application.yml"

# ====== 12. LayerDependencyTest.java（ArchUnit：分层依赖强制校验）======
# 单引号 here-string + token 替换：避免 Java 中的 ${...} 被 PowerShell 解析
$content = @'
__CR__
package __G__.architecture;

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
                .importPackages("__G__");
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
                .matching("__G__.(*)..")
                .should().beFreeOfCycles()
                .because("检测到包级别循环依赖。See: .qoder/rules/java-layer-dependency.mdc")
                .check(classes);
    }
}
'@
$content = $content.Replace('__CR__',$copyrightJava).Replace('__G__',$g)
Write-Utf8 -Path "$targetDir\backend\backend-test\src\test\java\$pkg\architecture\LayerDependencyTest.java" -Content $content
Write-Host "  ✓ LayerDependencyTest.java"

# ====== 13. CodeQualityTest.java（ArchUnit：代码质量/安全强制校验）======
$content = @'
__CR__
package __G__.architecture;

import __G__.domain.common.BaseEntity;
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
                .importPackages("__G__");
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
'@
$content = $content.Replace('__CR__',$copyrightJava).Replace('__G__',$g)
Write-Utf8 -Path "$targetDir\backend\backend-test\src\test\java\$pkg\architecture\CodeQualityTest.java" -Content $content
Write-Host "  ✓ CodeQualityTest.java"

# ====== 14. archunit.properties（脚手架空包容错）======
$content = @"
$copyrightHash
#
# 允许规则在"无匹配类"时不失败：脚手架初始阶段 controller/service/entity
# 等业务包可能为空。一旦对应业务类出现，规则将自动开始强制校验。
archRule.failOnEmptyShould=false
"@
Write-Utf8 -Path "$targetDir\backend\backend-test\src\test\resources\archunit.properties" -Content $content
Write-Host "  ✓ archunit.properties"

Write-Host ""
Write-Host "Java 基础设施 + ArchUnit 架构测试生成完成"
