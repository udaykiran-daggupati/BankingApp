<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer, com.banking.model.BankAccount, com.banking.dao.BankingDAO, java.util.List" %>
<%
  // Session guard
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }

  BankingDAO dao = new BankingDAO();
  List<BankAccount> accounts = dao.getAccountsByCustomer(customer.getCustId());

  double totalBalance = accounts.stream().mapToDouble(BankAccount::getBalance).sum();
  String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Dashboard — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .welcome-bar {
    background: linear-gradient(135deg, rgba(201,168,76,0.12), rgba(10,22,40,0.5));
    border: 1px solid rgba(201,168,76,0.2);
    border-radius: 12px;
    padding: 24px 28px;
    margin-bottom: 28px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .welcome-bar h3 {
    font-family: 'Cormorant Garamond', serif;
    font-size: 26px;
    font-weight: 400;
  }
  .welcome-bar h3 span { color: var(--gold); font-weight: 600; }
  .welcome-bar p { color: var(--muted); font-size: 13px; margin-top: 4px; }
  .acc-card {
    background: linear-gradient(135deg, #162444, #0f1c36);
    border: 1px solid rgba(201,168,76,0.25);
    border-radius: 14px;
    padding: 24px;
    margin-bottom: 14px;
    position: relative;
    overflow: hidden;
  }
  .acc-card::after {
    content: '';
    position: absolute;
    right: -20px; bottom: -20px;
    width: 120px; height: 120px;
    border-radius: 50%;
    background: radial-gradient(circle, rgba(201,168,76,0.08), transparent);
  }
  .acc-card .acc-type { font-size: 11px; color: var(--gold); text-transform: uppercase; letter-spacing: 2px; }
  .acc-card .acc-number { font-size: 13px; color: var(--muted); margin: 6px 0 14px; letter-spacing: 2px; }
  .acc-card .acc-balance {
    font-family: 'Cormorant Garamond', serif;
    font-size: 34px;
    font-weight: 600;
    color: var(--white);
  }
  .acc-card .acc-balance span { font-size: 18px; color: var(--gold); vertical-align: super; }
  .acc-card .acc-status { margin-top: 14px; }
  .section-title {
    font-family: 'Cormorant Garamond', serif;
    font-size: 22px;
    font-weight: 400;
    margin-bottom: 16px;
    padding-bottom: 10px;
    border-bottom: 1px solid rgba(255,255,255,0.06);
  }
  .two-col { display: grid; grid-template-columns: 1fr 1.5fr; gap: 28px; }
  @media(max-width:900px){ .two-col { grid-template-columns: 1fr; } }
</style>
</head>
<body>

<!-- NAVBAR -->
<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY<span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp" class="active">Dashboard</a>
    <a href="transfer.jsp">Transfer</a>
    <a href="loan.jsp">Loans</a>
    <a href="history.jsp">History</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <span><%= customer.getName() %></span>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <% if (msg != null && !msg.isEmpty()) { %>
  <div class="alert alert-success">✓ <%= msg %></div>
  <% } %>

  <!-- Welcome Banner -->
  <div class="welcome-bar">
    <div>
      <h3>Good day, <span><%= customer.getName().split(" ")[0] %></span> 👋</h3>
      <p>Here's your financial overview — <%= new java.util.Date().toString().substring(0,10) %></p>
    </div>
    <a href="createAccount.html" class="btn btn-outline">+ Open Account</a>
  </div>

  <!-- Stats Row -->
  <div class="stats-grid">
    <div class="stat-card">
      <div class="stat-icon">💰</div>
      <div class="stat-value">₹<%= String.format("%,.2f", totalBalance) %></div>
      <div class="stat-label">Total Balance</div>
    </div>
    <div class="stat-card">
      <div class="stat-icon">🏦</div>
      <div class="stat-value"><%= accounts.size() %></div>
      <div class="stat-label">Active Accounts</div>
    </div>
    <div class="stat-card">
      <div class="stat-icon">📞</div>
      <div class="stat-value" style="font-size:20px"><%= customer.getPhone() %></div>
      <div class="stat-label">Registered Mobile</div>
    </div>
    <div class="stat-card">
      <div class="stat-icon">✉️</div>
      <div class="stat-value" style="font-size:15px; padding-top:6px"><%= customer.getEmail() %></div>
      <div class="stat-label">Email ID</div>
    </div>
  </div>

  <div class="two-col">
    <!-- Left: Accounts -->
    <div>
      <div class="section-title">Your Accounts</div>
      <% if (accounts.isEmpty()) { %>
        <div class="alert alert-info">No accounts yet. <a href="createAccount.html" style="color:var(--gold)">Open your first account →</a></div>
      <% } else {
           for (BankAccount acc : accounts) { %>
        <div class="acc-card">
          <div class="acc-type"><%= acc.getAccType() %> Account</div>
          <div class="acc-number">Acc# <%= acc.getAccNumber() %></div>
          <div class="acc-balance"><span>₹</span><%= String.format("%,.2f", acc.getBalance()) %></div>
          <div class="acc-status">
            <span class="badge <%= acc.getStatus().equals("ACTIVE") ? "badge-success" : "badge-danger" %>">
              <%= acc.getStatus() %>
            </span>
            <span style="font-size:12px; color:var(--muted); margin-left:10px">ID: <%= acc.getAccId() %></span>
          </div>
        </div>
      <% } } %>
    </div>

    <!-- Right: Quick Services -->
    <div>
      <div class="section-title">Quick Services</div>
      <div class="services-grid">
        <a href="createAccount.html" class="service-card">
          <span class="service-icon">🏦</span>
          <div class="service-name">Open Account</div>
          <div class="service-desc">Savings, Current, FD, RD</div>
        </a>
        <a href="transfer.jsp" class="service-card">
          <span class="service-icon">💸</span>
          <div class="service-name">Fund Transfer</div>
          <div class="service-desc">Send money instantly</div>
        </a>
        <a href="checkBalance.jsp" class="service-card">
          <span class="service-icon">📊</span>
          <div class="service-name">Check Balance</div>
          <div class="service-desc">View with PIN auth</div>
        </a>
        <a href="loan.jsp" class="service-card">
          <span class="service-icon">🏠</span>
          <div class="service-name">Apply Loan</div>
          <div class="service-desc">Home, Car, Personal…</div>
        </a>
        <a href="history.jsp" class="service-card">
          <span class="service-icon">📋</span>
          <div class="service-name">Transactions</div>
          <div class="service-desc">View full history</div>
        </a>
        <a href="updatePassword.jsp" class="service-card">
          <span class="service-icon">🔐</span>
          <div class="service-name">Change Password</div>
          <div class="service-desc">Update credentials</div>
        </a>
      </div>
    </div>
  </div>
</div>

</body>
</html>
