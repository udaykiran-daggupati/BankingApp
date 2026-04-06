<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer" %>
<%
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }
  String emi      = (String) session.getAttribute("loanEmi");
  String loanType = (String) session.getAttribute("loanType");
  Object loanAmt  = session.getAttribute("loanAmt");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Loan Approved — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .success-wrap { max-width:520px; margin:80px auto; text-align:center; }
  .success-icon { font-size:72px; margin-bottom:20px; animation: pop 0.5s ease; }
  @keyframes pop { from{transform:scale(0)} to{transform:scale(1)} }
  .success-title { font-family:'Cormorant Garamond',serif; font-size:36px; font-weight:400; margin-bottom:8px; }
  .success-title span { color:var(--gold); }
  .loan-details { background:rgba(201,168,76,0.06); border:1px solid rgba(201,168,76,0.2); border-radius:12px; padding:24px; margin:28px 0; text-align:left; }
  .loan-detail-row { display:flex; justify-content:space-between; padding:10px 0; border-bottom:1px solid rgba(255,255,255,0.05); font-size:15px; }
  .loan-detail-row:last-child { border:none; }
  .loan-detail-row span:first-child { color:var(--muted); }
  .loan-detail-row span:last-child { color:var(--white); font-weight:600; }
</style>
</head>
<body>
<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY<span>BANK</span></a>
  <div class="nav-user">
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="success-wrap">
    <div class="success-icon">✅</div>
    <div class="success-title">Loan <span>Approved!</span></div>
    <p style="color:var(--muted); font-size:15px;">Congratulations! Your loan has been approved and the amount has been credited to your account.</p>

    <div class="loan-details">
      <div class="loan-detail-row">
        <span>Loan Type</span>
        <span><%= loanType != null ? loanType : "—" %></span>
      </div>
      <div class="loan-detail-row">
        <span>Loan Amount</span>
        <span style="color:var(--gold)">₹<%= loanAmt != null ? String.format("%,.2f", (Double) loanAmt) : "—" %></span>
      </div>
      <div class="loan-detail-row">
        <span>Monthly EMI</span>
        <span style="color:var(--success)">₹<%= emi != null ? emi : "—" %></span>
      </div>
      <div class="loan-detail-row">
        <span>Status</span>
        <span><span class="badge badge-success">APPROVED</span></span>
      </div>
    </div>

    <div style="display:flex; gap:12px; justify-content:center; flex-wrap:wrap;">
      <a href="dashboard.jsp" class="btn btn-primary" style="width:auto; padding:12px 32px">Go to Dashboard</a>
      <a href="loan.jsp" class="btn btn-outline" style="padding:12px 32px">Apply Another Loan</a>
    </div>
  </div>
</div>
</body>
</html>
