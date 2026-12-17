package com.app.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Provides JDBC connections to MySQL, supporting both Railway environment variables
 * and local Eclipse defaults.
 */
public class DBUtil {

    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/bus_booking?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "System";

    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("MySQL JDBC driver not found in WEB-INF/lib", e);
        }

        String explicitUrl = env("DB_URL");
        String railwayHost = env("MYSQLHOST");

        if (explicitUrl != null) {
            URL = explicitUrl;
            USER = envOrDefault("DB_USER", DEFAULT_USER);
            PASSWORD = envOrDefault("DB_PASSWORD", "");
        } else if (railwayHost != null) {
            String port = envOrDefault("MYSQLPORT", "3306");
            String db = envOrDefault("MYSQLDATABASE", "railway");
            URL = "jdbc:mysql://" + railwayHost + ":" + port + "/" + db
                    + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
            USER = envOrDefault("MYSQLUSER", "root");
            PASSWORD = envOrDefault("MYSQLPASSWORD", "");
        } else {
            URL = DEFAULT_URL;
            USER = DEFAULT_USER;
            PASSWORD = DEFAULT_PASSWORD;
        }
    }

    private DBUtil() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    private static String env(String key) {
        String value = System.getenv(key);
        return (value == null || value.trim().isEmpty()) ? null : value.trim();
    }

    private static String envOrDefault(String key, String fallback) {
        String value = env(key);
        return value != null ? value : fallback;
    }
}
