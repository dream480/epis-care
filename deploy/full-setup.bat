@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

echo ============================================
echo   EPIS care Premium - 서버 자동 설치 스크립트
echo ============================================
echo.

:: ── 경로 설정 (필요시 수정) ─────────────────────────
set DEPLOY_DIR=%~dp0
set TOMCAT_HOME=C:\tomcat9
set REPO_DIR=C:\epis-care-repo
set MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe
set MYSQL_USER=root
set MYSQL_PASS=서버_비밀번호_입력
:: ────────────────────────────────────────────────────

echo [사전 확인]

:: Java 확인
java -version >nul 2>&1
if errorlevel 1 (
    echo   [FAIL] Java가 설치되어 있지 않습니다.
    echo          JDK 17을 설치하고 JAVA_HOME 환경변수를 설정하세요.
    echo          다운로드: https://adoptium.net
    pause & exit /b 1
) else (
    for /f "tokens=3" %%v in ('java -version 2^>^&1 ^| findstr /i "version"') do (
        echo   [OK] Java: %%v
    )
)

:: MySQL 실행 확인 (포트 3306)
netstat -an | findstr ":3306" | findstr "LISTENING" >nul 2>&1
if errorlevel 1 (
    echo   [FAIL] MySQL이 실행 중이지 않습니다.
    echo          MySQL 8.0을 설치하고 서비스를 시작하세요.
    pause & exit /b 1
) else (
    echo   [OK] MySQL 실행 중 (포트 3306)
)

echo.
echo [1단계] Tomcat 설치 확인...
if exist "%TOMCAT_HOME%\bin\catalina.bat" (
    echo   [SKIP] 이미 설치됨: %TOMCAT_HOME%
) else (
    if not exist "%DEPLOY_DIR%tomcat9.zip" (
        echo   [FAIL] tomcat9.zip 파일이 없습니다. deploy 폴더를 확인하세요.
        pause & exit /b 1
    )
    echo   압축 해제 중...
    powershell -Command "Expand-Archive -Path '%DEPLOY_DIR%tomcat9.zip' -DestinationPath 'C:\' -Force"
    :: 압축 해제된 폴더명 확인 후 이름 변경
    for /d %%d in (C:\apache-tomcat-*) do (
        if not "%%d"=="%TOMCAT_HOME%" rename "%%d" tomcat9
    )
    echo   [OK] Tomcat 설치 완료: %TOMCAT_HOME%
)

echo.
echo [2단계] Maven 오프라인 저장소 설치...
if exist "%REPO_DIR%" (
    echo   [SKIP] 이미 있음: %REPO_DIR%
) else (
    if not exist "%DEPLOY_DIR%epis-care-repo.zip" (
        echo   [FAIL] epis-care-repo.zip 파일이 없습니다.
        pause & exit /b 1
    )
    echo   압축 해제 중...
    powershell -Command "Expand-Archive -Path '%DEPLOY_DIR%epis-care-repo.zip' -DestinationPath 'C:\' -Force"
    echo   [OK] 저장소 설치 완료: %REPO_DIR%
)

echo.
echo [3단계] DB 초기화...
if not exist "%MYSQL_BIN%" (
    echo   [WARN] mysql.exe를 찾지 못했습니다. MYSQL_BIN 경로를 확인하세요.
    echo          경로: %MYSQL_BIN%
) else (
    "%MYSQL_BIN%" -u %MYSQL_USER% -p%MYSQL_PASS% < "%DEPLOY_DIR%schema.sql" 2>nul
    if errorlevel 1 (
        echo   [WARN] DB 초기화 중 오류. 이미 초기화되었거나 비밀번호를 확인하세요.
    ) else (
        echo   [OK] DB 초기화 완료 (episcare)
    )
)

echo.
echo [4단계] DB 접속 설정 파일...
set DB_CONF=%TOMCAT_HOME%\conf\episcare-db.properties
if exist "%DB_CONF%" (
    echo   [SKIP] 이미 있음: %DB_CONF%
) else (
    copy /y "%DEPLOY_DIR%episcare-db.properties.sample" "%DB_CONF%" > nul
    echo   [OK] 설정 파일 생성: %DB_CONF%
    echo   ★ 중요: %DB_CONF% 파일을 열어 DB 비밀번호를 수정하세요!
)

echo.
echo [5단계] WAR 빌드...
:: 미리 빌드된 WAR가 있으면 사용, 없으면 오프라인 빌드
if exist "%DEPLOY_DIR%epis-care.war" (
    echo   [OK] 미리 빌드된 WAR 사용
    set WAR_SRC=%DEPLOY_DIR%epis-care.war
) else (
    echo   오프라인 빌드 중...
    cd /d "%DEPLOY_DIR%.."
    call mvn -s "%DEPLOY_DIR%settings-offline.xml" --offline clean package -q
    if errorlevel 1 (
        echo   [FAIL] 빌드 실패. epis-care-repo 설치 상태를 확인하세요.
        pause & exit /b 1
    )
    set WAR_SRC=%DEPLOY_DIR%..\target\epis-care-1.0-SNAPSHOT.war
)

echo.
echo [6단계] Tomcat 배포...
if exist "%TOMCAT_HOME%\webapps\epis-care"     rd /s /q "%TOMCAT_HOME%\webapps\epis-care"
if exist "%TOMCAT_HOME%\webapps\epis-care.war" del /f /q "%TOMCAT_HOME%\webapps\epis-care.war"
copy /y "%WAR_SRC%" "%TOMCAT_HOME%\webapps\epis-care.war" > nul
echo   [OK] WAR 배포 완료

echo.
echo [7단계] Tomcat 시작...
set JAVA_HOME_FOUND=
for /f "tokens=*" %%i in ('where java 2^>nul') do (
    set JAVA_HOME_FOUND=%%i
)
set CATALINA_HOME=%TOMCAT_HOME%
start "EPIS care Tomcat" cmd /k "chcp 65001 && %TOMCAT_HOME%\bin\catalina.bat run"

echo.
echo ============================================
echo   설치 완료!
echo   접속 주소: http://localhost:8080/epis-care/
echo.
echo   ★ 반드시 확인하세요:
echo     %TOMCAT_HOME%\conf\episcare-db.properties
echo     파일의 db.password 를 실제 MySQL 비밀번호로 수정
echo ============================================
pause
