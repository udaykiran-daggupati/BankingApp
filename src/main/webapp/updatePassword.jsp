<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer" %>
<%
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }
  String err = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Update Password — UDAY  Bank</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY <span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp">Dashboard</a>
    <a href="transfer.jsp">Transfer</a>
    <a href="loan.jsp">Loans</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="page-title">Change Password</div>
  <div class="page-subtitle">Update your login password securely</div>

  <div style="max-width:440px">
    <% if (err != null) { %>
      <div class="alert alert-danger">⚠ <%= err %></div>
    <% } %>

    <div class="card">
      <form action="updatePassword" method="post" id="pwdForm">
        <div class="form-group">
          <label>Current Password</label>
          <input type="password" name="oldPassword" class="form-control" placeholder="Enter current password" required>
        </div>
        <div class="form-group">
          <label>New Password</label>
          <input type="password" name="newPassword" id="np" class="form-control" placeholder="Min. 8 characters" minlength="8" required>
        </div>
        <div class="form-group">
          <label>Confirm New Password</label>
          <input type="password" id="cp" class="form-control" placeholder="Repeat new password" required>
        </div>

        <div style="background:rgba(201,168,76,0.06); border:1px solid rgba(201,168,76,0.2); border-radius:8px; padding:14px; margin-bottom:20px; font-size:13px; color:var(--muted);">
          🔐 Use a strong password with letters, numbers, and symbols.
        </div>

        <button type="submit" class="btn btn-primary">Update Password</button>
      </form>
    </div>
  </div>
</div>

<script>
  document.getElementById('pwdForm').addEventListener('submit', function(e) {
    const np = document.getElementById('np').value;
    const cp = document.getElementById('cp').value;
    if (np !== cp) {
      e.preventDefault();
      alert('New passwords do not match!');
    }
  });
</script>
</body>
</html>
