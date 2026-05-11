@echo off
:: =====================================================
:: EPIS care - Windows Server 배포 스크립트
:: 실행 전: TOMCAT_HOME, WAR_PATH 경로를 환경에 맞게 수정
:: =====================================================

set TOMCAT_HOME=C:\tomcat9
set WAR_SRC=..\target\epis-care-1.0-SNAPSHOT.war
set WAR_DST=%TOMCAT_HOME%\webapps\epis-care.war

echo [1/3] 기존 배포 제거 중...
if exist "%TOMCAT_HOME%\webapps\epis-care"     rd /s /q "%TOMCAT_HOME%\webapps\epis-care"
if exist "%TOMCAT_HOME%\webapps\epis-care.war" del /f /q "%TOMCAT_HOME%\webapps\epis-care.war"

echo [2/3] WAR 파일 복사 중...
copy /y "%WAR_SRC%" "%WAR_DST%"
if errorlevel 1 (
    echo 오류: WAR 파일 복사 실패. 먼저 mvn clean package 를 실행하세요.
    pause & exit /b 1
)

echo [3/3] 배포 완료!
echo 접속 주소: http://서버IP:8080/epis-care/
pause
