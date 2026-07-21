# ============================================================
# Step 2：生成后端 Maven 配置 + Checkstyle 规则（机器强制层 L2）
# 变量来源：run.ps1 已 dot-source vars.ps1
# ============================================================

$g = $groupId
$a = $artifactId
$d = $displayName
$pn = $projectName
$db = $dbName
$p = $port
$du = $dbUsername
$dp = $dbPassword
$cr = $copyrightHtml

# ====== 父 pom.xml（含 Checkstyle + JaCoCo + ArchUnit 版本管理）======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.0</version>
        <relativePath/>
    </parent>
    <groupId>__GROUP__</groupId>
    <artifactId>__ARTIFACT__-backend</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>
    <name>__DISPLAY__ Backend</name>
    <description>__DISPLAY__ 组件化工程 - 后端聚合</description>
    <modules>
        <module>api</module>
        <module>business</module>
        <module>framework</module>
        <module>domain</module>
        <module>business-test</module>
        <module>backend-test</module>
    </modules>
    <properties>
        <java.version>17</java.version>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <mybatis-spring-boot.version>3.0.3</mybatis-spring-boot.version>
        <mysql-connector.version>8.0.33</mysql-connector.version>
        <!-- Harness Engineering 质量工具版本（均兼容 Java 17） -->
        <archunit.version>__ARCHUNIT_VER__</archunit.version>
        <checkstyle.version>__CHECKSTYLE_VER__</checkstyle.version>
        <maven-checkstyle-plugin.version>__CS_PLUGIN_VER__</maven-checkstyle-plugin.version>
        <jacoco.version>__JACOCO_VER__</jacoco.version>
        <!-- 多模块共享的 Checkstyle 配置路径：指向 mvn 启动目录（聚合根 backend）下的 config 目录，
             对所有子模块取值一致。请在 backend/ 目录下执行 mvn（CI 已配 working-directory: backend） -->
        <checkstyle.config.location>${session.executionRootDirectory}/config/checkstyle/checkstyle.xml</checkstyle.config.location>
    </properties>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>__GROUP__</groupId>
                <artifactId>__ARTIFACT__-framework</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>__GROUP__</groupId>
                <artifactId>__ARTIFACT__-domain</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>org.mybatis.spring.boot</groupId>
                <artifactId>mybatis-spring-boot-starter</artifactId>
                <version>${mybatis-spring-boot.version}</version>
            </dependency>
            <dependency>
                <groupId>mysql</groupId>
                <artifactId>mysql-connector-java</artifactId>
                <version>${mysql-connector.version}</version>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-failsafe-plugin</artifactId>
                <version>3.2.5</version>
                <configuration>
                    <includes><include>**/*IT.java</include></includes>
                </configuration>
                <executions>
                    <execution>
                        <goals><goal>integration-test</goal><goal>verify</goal></goals>
                    </execution>
                </executions>
            </plugin>
            <!-- Checkstyle：代码风格 / 复杂度的机器强制校验，绑定到 verify 阶段 -->
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-checkstyle-plugin</artifactId>
                <version>${maven-checkstyle-plugin.version}</version>
                <dependencies>
                    <dependency>
                        <groupId>com.puppycrawl.tools</groupId>
                        <artifactId>checkstyle</artifactId>
                        <version>${checkstyle.version}</version>
                    </dependency>
                </dependencies>
                <configuration>
                    <configLocation>${checkstyle.config.location}</configLocation>
                    <consoleOutput>true</consoleOutput>
                    <failsOnError>true</failsOnError>
                    <failOnViolation>true</failOnViolation>
                    <linkXRef>false</linkXRef>
                </configuration>
                <executions>
                    <execution>
                        <id>checkstyle-check</id>
                        <phase>verify</phase>
                        <goals><goal>check</goal></goals>
                    </execution>
                </executions>
            </plugin>
            <!-- JaCoCo：测试覆盖率。脚手架阶段仅生成报告、不设门禁；
                 业务铺开后可加 check 目标（LINE >= 0.80）升级为硬门禁。 -->
            <plugin>
                <groupId>org.jacoco</groupId>
                <artifactId>jacoco-maven-plugin</artifactId>
                <version>${jacoco.version}</version>
                <executions>
                    <execution>
                        <id>prepare-agent</id>
                        <goals><goal>prepare-agent</goal></goals>
                    </execution>
                    <execution>
                        <id>report</id>
                        <phase>verify</phase>
                        <goals><goal>report</goal></goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d).Replace('__ARCHUNIT_VER__',$archunitVersion).Replace('__CHECKSTYLE_VER__',$checkstyleVersion).Replace('__CS_PLUGIN_VER__',$checkstylePluginVer).Replace('__JACOCO_VER__',$jacocoVersion)
Write-Utf8 -Path "$targetDir\backend\pom.xml" -Content $content
Write-Host "  ✓ backend/pom.xml（含 Checkstyle + JaCoCo）"

# ====== api/pom.xml ======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-api</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ API</name>
    <dependencies>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-framework</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-business</artifactId><version>${project.version}</version></dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
                <configuration>
                    <mainClass>__GROUP__.api.__PROJECT_NAME__Application</mainClass>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d).Replace('__PROJECT_NAME__',$pn)
Write-Utf8 -Path "$targetDir\backend\api\pom.xml" -Content $content
Write-Host "  ✓ backend/api/pom.xml"

# ====== domain/pom.xml ======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-domain</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ Domain</name>
    <dependencies>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-framework</artifactId></dependency>
        <dependency><groupId>org.mybatis.spring.boot</groupId><artifactId>mybatis-spring-boot-starter</artifactId></dependency>
        <dependency><groupId>mysql</groupId><artifactId>mysql-connector-java</artifactId><scope>runtime</scope></dependency>
    </dependencies>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d)
Write-Utf8 -Path "$targetDir\backend\domain\pom.xml" -Content $content
Write-Host "  ✓ backend/domain/pom.xml"

# ====== business/pom.xml ======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-business</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ Business</name>
    <dependencies>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-framework</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter</artifactId></dependency>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-domain</artifactId><version>${project.version}</version></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
    </dependencies>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d)
Write-Utf8 -Path "$targetDir\backend\business\pom.xml" -Content $content
Write-Host "  ✓ backend/business/pom.xml"

# ====== framework/pom.xml ======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-framework</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ Framework</name>
    <description>基础工具类库，所有工程依赖的公共基础设施</description>
    <dependencies><!-- 无外部依赖，纯 JDK 工具类 --></dependencies>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d)
Write-Utf8 -Path "$targetDir\backend\framework\pom.xml" -Content $content
Write-Host "  ✓ backend/framework/pom.xml"

# ====== business-test/pom.xml ======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-business-test</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ Business Integration Test</name>
    <dependencies>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-business</artifactId><version>${project.version}</version></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
    </dependencies>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d)
Write-Utf8 -Path "$targetDir\backend\business-test\pom.xml" -Content $content
Write-Host "  ✓ backend/business-test/pom.xml"

# ====== backend-test/pom.xml（含 ArchUnit：架构分层机器强制校验）======
$content = @'
<?xml version="1.0" encoding="UTF-8"?>
__CR__
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-backend</artifactId><version>1.0.0</version></parent>
    <artifactId>__ARTIFACT__-backend-test</artifactId>
    <packaging>jar</packaging>
    <name>__DISPLAY__ Backend API Integration Test</name>
    <dependencies>
        <dependency><groupId>__GROUP__</groupId><artifactId>__ARTIFACT__-api</artifactId><version>${project.version}</version></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
        <!-- ArchUnit：分层依赖 / 代码质量的机器强制校验（backend-test 可扫到全部 __GROUP__ 类） -->
        <dependency>
            <groupId>com.tngtech.archunit</groupId>
            <artifactId>archunit-junit5</artifactId>
            <version>${archunit.version}</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
'@
$content = $content.Replace('__CR__',$cr).Replace('__GROUP__',$g).Replace('__ARTIFACT__',$a).Replace('__DISPLAY__',$d)
Write-Utf8 -Path "$targetDir\backend\backend-test\pom.xml" -Content $content
Write-Host "  ✓ backend/backend-test/pom.xml（含 ArchUnit）"

# ====== api application.yml ======
$content = @"
$copyrightHash

server:
  port: ${p}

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
Write-Utf8 -Path "$targetDir\backend\api\src\main\resources\application.yml" -Content $content
Write-Host "  ✓ application.yml"

# ====== Checkstyle 规则配置（机器强制层）======
$content = @'
<?xml version="1.0"?>
<!--
  Copyright (c) __DATE__ Qoder. All rights reserved.
-->
<!DOCTYPE module PUBLIC
    "-//Checkstyle//DTD Checkstyle Configuration 1.3//EN"
    "https://checkstyle.org/dtds/configuration_1_3.dtd">

<!--
  Harness Engineering — Checkstyle 配置

  每条规则的错误信息都包含三要素：问题是什么、怎么修、去哪看文档。
  Agent 读到报错后就能自动修复，不需要额外提示。

  放置位置：backend/config/checkstyle/checkstyle.xml
  适用版本：Checkstyle 10.x（支持 Java 17）
-->
<module name="Checker">
    <property name="charset" value="UTF-8"/>
    <property name="severity" value="error"/>

    <!-- 文件级规则：单文件不超过 300 行 -->
    <module name="FileLength">
        <property name="max" value="300"/>
        <message key="maxLen.file"
            value="❌ 文件超过 300 行（当前 {0,number,integer} 行）。 ✅ FIX: 拆分为更小的类，将辅助逻辑移至工具类。 📖 See: .qoder/rules/code-complexity.mdc"/>
    </module>

    <module name="TreeWalker">

        <!-- 禁止 System.out.println -->
        <module name="RegexpSinglelineJava">
            <property name="format" value="System\.out\.print"/>
            <property name="ignoreComments" value="true"/>
            <property name="message"
                value="❌ 禁止 System.out.println。 ✅ FIX: private static final Logger log = LoggerFactory.getLogger(X.class); 或使用 @Slf4j。 📖 See: .qoder/rules/java-api-logging.mdc"/>
        </module>

        <!-- 禁止 e.printStackTrace() -->
        <module name="RegexpSinglelineJava">
            <property name="format" value="\.printStackTrace\(\)"/>
            <property name="ignoreComments" value="true"/>
            <property name="message"
                value="❌ 禁止 e.printStackTrace()。 ✅ FIX: log.error(&quot;描述上下文&quot;, e); 📖 See: .qoder/rules/java-api-logging.mdc"/>
        </module>

        <!-- 提示 TODO/FIXME -->
        <module name="RegexpSinglelineJava">
            <property name="format" value="//\s*(TODO|FIXME)\s"/>
            <property name="ignoreComments" value="false"/>
            <property name="message"
                value="⚠️ 发现 TODO/FIXME 标记，请确认是否需要处理。 ✅ FIX: 完成待办事项或创建 issue 跟踪后移除标记。"/>
            <property name="severity" value="warning"/>
        </module>

        <!-- 单方法不超过 50 行 -->
        <module name="MethodLength">
            <property name="max" value="50"/>
            <property name="countEmpty" value="false"/>
            <message key="maxLen.method"
                value="❌ 方法超过 50 行（当前 {0,number,integer} 行）。 ✅ FIX: 提取子方法，每个方法只做一件事。 📖 See: .qoder/rules/code-complexity.mdc"/>
        </module>

        <!-- 方法参数不超过 5 个 -->
        <module name="ParameterNumber">
            <property name="max" value="5"/>
            <property name="ignoreOverriddenMethods" value="true"/>
            <message key="maxParam"
                value="❌ 方法参数超过 5 个（当前 {0,number,integer} 个）。 ✅ FIX: 将参数封装为对象（Form/Query）。 📖 See: .qoder/rules/java-service-layer.mdc"/>
        </module>

        <!-- 嵌套不超过 3 层 -->
        <module name="NestedIfDepth">
            <property name="max" value="3"/>
            <message key="nested.if.depth"
                value="❌ if 嵌套超过 3 层（当前 {0,number,integer} 层）。 ✅ FIX: 使用早返回（guard clause）减少嵌套。 📖 See: .qoder/rules/java-early-return.mdc"/>
        </module>

        <!-- 禁止未使用的 import -->
        <module name="UnusedImports">
            <message key="import.unused"
                value="❌ 未使用的 import。 ✅ FIX: 删除该行 import。"/>
        </module>

        <!-- 禁止通配符 import -->
        <module name="AvoidStarImport">
            <message key="import.star"
                value="❌ 禁止通配符 import（import xxx.*）。 ✅ FIX: 改为具体类的 import。"/>
        </module>

        <!-- 空 catch 块检查 -->
        <module name="EmptyCatchBlock">
            <property name="exceptionVariableName" value="expected|ignore"/>
            <message key="catch.block.empty"
                value="❌ 空的 catch 块会吞掉异常。 ✅ FIX: 至少记录日志 log.error(&quot;xxx&quot;, e); 或添加注释说明为何忽略。 📖 See: .qoder/rules/java-exception.mdc"/>
        </module>

        <!-- Magic Number 检查 -->
        <module name="MagicNumber">
            <property name="ignoreNumbers" value="-1, 0, 1, 2"/>
            <property name="ignoreHashCodeMethod" value="true"/>
            <property name="ignoreAnnotation" value="true"/>
            <message key="magic.number"
                value="❌ 禁止魔数 {0}。 ✅ FIX: 提取为有意义的常量（private static final int MAX_RETRY = 3;）。 📖 See: .qoder/rules/java-naming.mdc"/>
        </module>

    </module>
</module>
'@
$content = $content.Replace('__DATE__',$date)
Write-Utf8 -Path "$targetDir\backend\config\checkstyle\checkstyle.xml" -Content $content
Write-Host "  ✓ config/checkstyle/checkstyle.xml"

Write-Host ""
Write-Host "后端配置 + Checkstyle 规则生成完成"
