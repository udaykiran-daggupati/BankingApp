package com.banking.dao;

import java.sql.Connection;
import java.sql.DriverManager;

public class DB {

    private static final String DB_URL =
        "jdbc:mysql://localhost:3306/banking_db?useSSL=false&serverTimezone=UTC";

    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "admin123";

    public static Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }
}