@echo off
:: =====================================================
:: EPIS care - Windows Server 배포 스크립트 (오프라인)
:: 사전 준비:
::   1. epis-care-repo.zip → C:\epis-care-repo 에 압축 해제
::   2. settings-offline.xml → C:\epis-care-settings.xml 로 복사
::   3. episcare-db.properties.sample → C:\tomcat9\conf\episcare-db.properties 복사 후 비밀번호 수정
:: =====================================================

set TOMCAT_HOME=C:\tomcat9
set SETTINGS=C:\epis-care-settings.xml
set WAR_DST=%TOMCAT_HOME%\webapps\epis-care.war

echo [1/3] 오프라인 빌드 중...
call mvn -s "%SETTINGS%" --offline clean package -q
if errorlevel 1 (
    echo 오류: 빌드 실패. epis-care-repo 압축을 C:\epis-care-repo 에 풀었는지 확인하세요.
    pause & exit /b 1
)

echo [2/3] 기존 배포 제거 중...
if exist "%TOMCAT_HOME%\webapps\epis-care"     rd /s /q "%TOMCAT_HOME%\webapps\epis-care"
if exist "%TOMCAT_HOME%\webapps\epis-care.war" del /f /q "%TOMCAT_HOME%\webapps\epis-care.war"

echo [3/3] WAR 배포 중...
copy /y "target\epis-care-1.0-SNAPSHOT.war" "%WAR_DST%"

echo 완료! 접속: http://서버IP:8080/epis-care/
pause
