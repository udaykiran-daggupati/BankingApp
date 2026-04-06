<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.io.*, java.net.*" %>
<!DOCTYPE html>
<html>
<head>
<title>Banking App - Full Diagnostic</title>
<style>
  body { font-family: monospace; background: #0a0a0a; color: #fff; padding: 30px; }
  h1   { color: #f0c040; }
  h2   { color: #aaa; border-bottom: 1px solid #333; padding-bottom: 6px; margin-top: 30px; }
  .ok  { color: #2dce89; font-weight: bold; }
  .err { color: #f5365c; font-weight: bold; }
  .box { background: #111; border: 1px solid #333; border-radius: 8px;
         padding: 16px; margin: 10px 0; font-size: 14px; line-height: 1.8; }
  .fix { background: #1a1a00; border: 1px solid #f0c040;
         border-radius: 8px; padding: 14px; margin: 10px 0; color: #f0c040; }
</style>
</head>
<body>
<h1>🔍 Banking App — Full Diagnostic Report</h1>
<p style="color:#888">Generated: <%= new java.util.Date() %></p>

<%
// ══════════════════════════════════════════════
// TEST 1 — JAVA VERSION
// ══════════════════════════════════════════════
%>
<h2>TEST 1 — Java Version</h2>
<div class="box">
<%
  String javaVersion = System.getProperty("java.version");
  String javaHome    = System.getProperty("java.home");
  out.println("Java Version : " + javaVersion + "<br>");
  out.println("Java Home    : " + javaHome + "<br>");
  if (javaVersion != null) {
    out.println("<span class='ok'>✅ Java is working</span>");
  } else {
    out.println("<span class='err'>❌ Java version not found</span>");
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// TEST 2 — MYSQL JAR CHECK
// ══════════════════════════════════════════════
%>
<h2>TEST 2 — MySQL JDBC Driver</h2>
<div class="box">
<%
  try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    out.println("<span class='ok'>✅ mysql-connector JAR found and loaded successfully</span>");
  } catch (ClassNotFoundException e) {
    out.println("<span class='err'>❌ mysql-connector JAR NOT FOUND</span><br>");
    out.println("Error: " + e.getMessage() + "<br><br>");
    out.println("<b>FIX:</b> Download mysql-connector-j-8.x.x.jar and place it in:<br>");
    out.println("&nbsp;&nbsp;BankingApp/src/main/webapp/WEB-INF/lib/");
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// TEST 3 — MYSQL CONNECTION
// ══════════════════════════════════════════════
%>
<h2>TEST 3 — MySQL Database Connection</h2>
<div class="box">
<%
  // Try multiple common passwords
  String[] passwords = {"admin123", "", "root", "mysql", "admin", "1234", "password", "root123"};
  String   dbUrl     = "jdbc:mysql://localhost:3306/banking_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
  String   dbUser    = "root";

  boolean connected  = false;
  String  goodPass   = "";

  for (String pwd : passwords) {
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      Connection testConn = DriverManager.getConnection(dbUrl, dbUser, pwd);
      testConn.close();
      connected = true;
      goodPass  = pwd.isEmpty() ? "(blank/empty)" : pwd;
      break;
    } catch (Exception e) {
      // try next
    }
  }

  if (connected) {
    out.println("<span class='ok'>✅ Connected to banking_db successfully!</span><br>");
    out.println("Working password: <b style='color:#f0c040'>" + goodPass + "</b><br><br>");
    out.println("➡️ Update DB.java: DB_PASSWORD = \"" + (goodPass.equals("(blank/empty)") ? "" : goodPass) + "\"");
  } else {
    out.println("<span class='err'>❌ Cannot connect to banking_db with any common password</span><br><br>");
%>
    <div class="fix">
      <b>Possible causes:</b><br>
      1. MySQL server is not running → open Services → start MySQL80<br>
      2. Database 'banking_db' does not exist → run setup SQL<br>
      3. Password is not a common one → check your MySQL Workbench password<br>
    </div>
<%
    // Try connecting without specifying DB to check if MySQL itself works
    String baseUrl = "jdbc:mysql://localhost:3306/?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    boolean mysqlRunning = false;
    for (String pwd : passwords) {
      try {
        Connection testConn = DriverManager.getConnection(baseUrl, dbUser, pwd);
        testConn.close();
        mysqlRunning = true;
        out.println("<span class='ok'>✅ MySQL server IS running</span> but 'banking_db' database missing!<br>");
        out.println("Working MySQL password: <b style='color:#f0c040'>" + (pwd.isEmpty() ? "(blank)" : pwd) + "</b><br>");
        out.println("<br><div class='fix'>FIX: Run this in MySQL Workbench:<br>");
        out.println("CREATE DATABASE IF NOT EXISTS banking_db;</div>");
        break;
      } catch (Exception e2) { }
    }
    if (!mysqlRunning) {
      out.println("<span class='err'>❌ MySQL server is NOT running or wrong credentials</span><br>");
      out.println("<div class='fix'>FIX: Open Windows Services → find MySQL80 → click Start</div>");
    }
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// TEST 4 — DATABASE & TABLES CHECK
// ══════════════════════════════════════════════
%>
<h2>TEST 4 — Tables in banking_db</h2>
<div class="box">
<%
  String[] pwords = {"admin123", "", "root", "mysql", "admin", "1234", "password", "root123"};
  String   url2   = "jdbc:mysql://localhost:3306/banking_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
  Connection conn2 = null;

  for (String pw : pwords) {
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn2 = DriverManager.getConnection(url2, "root", pw);
      break;
    } catch (Exception e) { }
  }

  if (conn2 != null) {
    try {
      String[] requiredTables = {"customer", "bank_account", "transactions", "loan"};
      DatabaseMetaData meta   = conn2.getMetaData();

      for (String table : requiredTables) {
        ResultSet rs = meta.getTables(null, null, table, new String[]{"TABLE"});
        if (rs.next()) {
          out.println("<span class='ok'>✅ Table '" + table + "' EXISTS</span><br>");

          // Count rows
          Statement st     = conn2.createStatement();
          ResultSet countRs = st.executeQuery("SELECT COUNT(*) FROM " + table);
          if (countRs.next()) {
            out.println("&nbsp;&nbsp;&nbsp;→ Rows: " + countRs.getInt(1) + "<br>");
          }
        } else {
          out.println("<span class='err'>❌ Table '" + table + "' is MISSING</span><br>");
        }
      }
      conn2.close();
    } catch (Exception e) {
      out.println("<span class='err'>Error checking tables: " + e.getMessage() + "</span>");
    }
  } else {
    out.println("<span class='err'>❌ Could not connect to check tables</span>");
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// TEST 5 — INSERT TEST ROW
// ══════════════════════════════════════════════
%>
<h2>TEST 5 — Live Insert Test (Register Simulation)</h2>
<div class="box">
<%
  String[] pw3 = {"admin123", "", "root", "mysql", "admin", "1234", "password", "root123"};
  String   url3 = "jdbc:mysql://localhost:3306/banking_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
  Connection conn3 = null;

  for (String pw : pw3) {
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn3 = DriverManager.getConnection(url3, "root", pw);
      break;
    } catch (Exception e) { }
  }

  if (conn3 != null) {
    try {
      // Delete test row if exists
      PreparedStatement del = conn3.prepareStatement("DELETE FROM customer WHERE email = ?");
      del.setString(1, "diagnostic@test.com");
      del.executeUpdate();

      // Try inserting
      PreparedStatement ins = conn3.prepareStatement(
        "INSERT INTO customer(name, email, password, phone, address) VALUES(?,?,?,?,?)");
      ins.setString(1, "Diagnostic Test");
      ins.setString(2, "diagnostic@test.com");
      ins.setString(3, "test1234");
      ins.setLong(4, 9876543210L);
      ins.setString(5, "Test City");
      int rows = ins.executeUpdate();

      if (rows > 0) {
        out.println("<span class='ok'>✅ INSERT worked! Registration logic is fine.</span><br>");
        out.println("Test row inserted successfully into customer table.<br><br>");
        out.println("➡️ The DB works — problem was only the password in DB.java");

        // Clean up
        del.setString(1, "diagnostic@test.com");
        del.executeUpdate();
        out.println("<br>Test row cleaned up ✅");
      }
      conn3.close();

    } catch (Exception e) {
      out.println("<span class='err'>❌ INSERT failed: " + e.getMessage() + "</span><br><br>");
      out.println("<div class='fix'>This means the table structure is wrong.<br>");
      out.println("Run the full SQL setup script again in MySQL Workbench.</div>");
    }
  } else {
    out.println("<span class='err'>❌ Cannot connect to DB — fix connection first (see Test 3)</span>");
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// TEST 6 — WEB-INF/lib JAR FILES
// ══════════════════════════════════════════════
%>
<h2>TEST 6 — WEB-INF/lib JAR Files</h2>
<div class="box">
<%
  String libPath = application.getRealPath("/WEB-INF/lib");
  out.println("WEB-INF/lib path: " + libPath + "<br><br>");

  java.io.File libDir = new java.io.File(libPath);
  if (libDir.exists() && libDir.isDirectory()) {
    java.io.File[] files = libDir.listFiles();
    if (files != null && files.length > 0) {
      out.println("<span class='ok'>✅ JAR files found:</span><br>");
      for (java.io.File f : files) {
        out.println("&nbsp;&nbsp;📦 " + f.getName() + "<br>");
      }
    } else {
      out.println("<span class='err'>❌ lib folder is EMPTY — no JARs found!</span><br>");
      out.println("<div class='fix'>Add mysql-connector-j-8.x.x.jar to WEB-INF/lib folder</div>");
    }
  } else {
    out.println("<span class='err'>❌ WEB-INF/lib folder does NOT exist!</span><br>");
    out.println("<div class='fix'>Create the lib folder and add mysql-connector JAR</div>");
  }
%>
</div>

<%
// ══════════════════════════════════════════════
// FINAL SUMMARY
// ══════════════════════════════════════════════
%>
<h2>📋 Summary & Next Steps</h2>
<div class="fix" style="font-size:15px; line-height:2;">
  After reading all tests above:<br>
  1. Note which tests show ❌<br>
  2. Follow the FIX shown under each ❌<br>
  3. Update DB.java with the working password shown in Test 3<br>
  4. Restart Tomcat in Eclipse<br>
  5. Try registering again at /BankingApp/register.html<br>
</div>

</body>
</html>
