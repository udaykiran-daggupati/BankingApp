<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer, com.banking.model.BankAccount, com.banking.dao.BankingDAO, java.util.List" %>
<%
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }
  BankingDAO dao = new BankingDAO();
  List<BankAccount> accounts = dao.getAccountsByCustomer(customer.getCustId());

  // Handle POST
  Double balance = null;
  String balErr  = null;
  if ("POST".equals(request.getMethod())) {
    int    accId = Integer.parseInt(request.getParameter("accId"));
    String pin   = request.getParameter("pin");
    double bal   = dao.checkBalance(accId, pin);
    if (bal >= 0) balance = bal;
    else           balErr = "Invalid account ID or PIN. Please try again.";
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Check Balance — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY<span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp">Dashboard</a>
    <a href="transfer.jsp">Transfer</a>
    <a href="loan.jsp">Loans</a>
    <a href="history.jsp">History</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="page-title">Check Balance</div>
  <div class="page-subtitle">Verify your account balance using your PIN</div>

  <div style="max-width:480px">
    <% if (balErr != null) { %>
      <div class="alert alert-danger">⚠ <%= balErr %></div>
    <% } %>

    <% if (balance != null) { %>
      <div style="background:linear-gradient(135deg,#162444,#0f1c36); border:1px solid rgba(201,168,76,0.3); border-radius:14px; padding:36px; text-align:center; margin-bottom:24px;">
        <div style="font-size:12px; color:var(--gold); letter-spacing:2px; text-transform:uppercase; margin-bottom:12px;">Available Balance</div>
        <div style="font-family:'Cormorant Garamond',serif; font-size:52px; font-weight:700; color:var(--white);">
          <span style="font-size:24px; color:var(--gold); vertical-align:super;">₹</span><%= String.format("%,.2f", balance) %>
        </div>
        <div style="margin-top:16px; font-size:13px; color:var(--muted);">Balance as of <%= new java.util.Date() %></div>
        <div style="margin-top:20px">
          <a href="transfer.jsp" class="btn btn-outline" style="margin-right:10px">Transfer Funds</a>
          <a href="checkBalance.jsp" class="btn btn-outline">Check Again</a>
        </div>
      </div>
    <% } %>

    <div class="card">
      <div style="font-size:16px; font-weight:600; margin-bottom:20px;">Verify with PIN</div>
      <form action="checkBalance.jsp" method="post">
        <div class="form-group">
          <label>Select Account</label>
          <select name="accId" class="form-control" required>
            <option value="">— Choose account —</option>
            <% for (BankAccount acc : accounts) { %>
              <option value="<%= acc.getAccId() %>">
                <%= acc.getAccType() %> — <%= acc.getAccNumber() %>
              </option>
            <% } %>
          </select>
        </div>
        <div class="form-group">
          <label>4-Digit PIN</label>
          <input type="password" name="pin" class="form-control" placeholder="••••" maxlength="4" required>
        </div>
        <button type="submit" class="btn btn-primary">Check Balance</button>
      </form>
    </div>
  </div>
</div>
</body>
</html>
