package com.episcare.db;

import java.io.FileInputStream;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DBUtil {

    private static final String DB_URL;
    private static final String DB_USER;
    private static final String DB_PASSWORD;

    static {
        Properties props = new Properties();

        // 1순위: Tomcat conf 디렉터리 옆 episcare-db.properties (운영 서버)
        String catalinaHome = System.getProperty("catalina.home", "");
        String externalPath = catalinaHome + "/conf/episcare-db.properties";

        try (InputStream in = new FileInputStream(externalPath)) {
            props.load(in);
        } catch (Exception e) {
            // 2순위: classpath 내 db.properties (로컬 개발용)
            try (InputStream in = DBUtil.class.getClassLoader()
                    .getResourceAsStream("db.properties")) {
                if (in != null) props.load(in);
            } catch (Exception ex) {
                // 3순위: 하드코딩 기본값 (fallback)
            }
        }

        DB_URL      = props.getProperty("db.url",
                "jdbc:mysql://localhost:3306/episcare?useSSL=false&serverTimezone=Asia/Seoul&allowPublicKeyRetrieval=true&characterEncoding=UTF-8");
        DB_USER     = props.getProperty("db.user",     "root");
        DB_PASSWORD = props.getProperty("db.password", "1234");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL Driver not found", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }

    public static void close(AutoCloseable... resources) {
        for (AutoCloseable r : resources) {
            if (r != null) {
                try { r.close(); } catch (Exception ignored) {}
            }
        }
    }
}
