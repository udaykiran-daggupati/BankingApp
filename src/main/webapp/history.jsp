<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer, com.banking.model.BankAccount, com.banking.dao.BankingDAO, java.util.List" %>
<%
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }
  BankingDAO dao = new BankingDAO();
  List<BankAccount> accounts = dao.getAccountsByCustomer(customer.getCustId());

  int selectedAccId = 0;
  List<String[]> txns = null;
  if (request.getParameter("accId") != null) {
    selectedAccId = Integer.parseInt(request.getParameter("accId"));
    txns = dao.getTransactionHistory(selectedAccId);
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Transaction History — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY<span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp">Dashboard</a>
    <a href="transfer.jsp">Transfer</a>
    <a href="loan.jsp">Loans</a>
    <a href="history.jsp" class="active">History</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="page-title">Transaction History</div>
  <div class="page-subtitle">View your last 20 transactions for any account</div>

  <!-- Account selector -->
  <form method="get" style="margin-bottom:24px; display:flex; gap:12px; align-items:flex-end;">
    <div class="form-group" style="margin:0; flex:1; max-width:360px;">
      <label>Select Account</label>
      <select name="accId" class="form-control">
        <option value="">— Choose account —</option>
        <% for (BankAccount acc : accounts) { %>
          <option value="<%= acc.getAccId() %>" <%= acc.getAccId() == selectedAccId ? "selected" : "" %>>
            <%= acc.getAccType() %> — <%= acc.getAccNumber() %>
          </option>
        <% } %>
      </select>
    </div>
    <button type="submit" class="btn btn-outline" style="height:48px; padding:0 24px;">View History</button>
  </form>

  <% if (txns != null) { %>
    <% if (txns.isEmpty()) { %>
      <div class="alert alert-info">No transactions found for this account.</div>
    <% } else { %>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>#</th>
              <th>Type</th>
              <th>Amount</th>
              <th>Description</th>
              <th>Date & Time</th>
            </tr>
          </thead>
          <tbody>
            <% int i = 1; for (String[] txn : txns) {
               String type   = txn[0];
               double amt    = Double.parseDouble(txn[1]);
               String desc   = txn[2] != null ? txn[2] : "—";
               String date   = txn[3] != null ? txn[3] : "—";
               boolean credit = type.equals("CREDIT") || type.equals("LOAN_CREDIT");
               boolean debit  = type.equals("DEBIT");
            %>
            <tr>
              <td style="color:var(--muted)"><%= i++ %></td>
              <td>
                <span class="badge <%= credit ? "badge-success" : (debit ? "badge-danger" : "badge-warning") %>">
                  <%= type %>
                </span>
              </td>
              <td style="color: <%= credit ? "var(--success)" : "var(--danger)" %>; font-weight:600;">
                <%= credit ? "+" : "-" %>₹<%= String.format("%,.2f", amt) %>
              </td>
              <td><%= desc %></td>
              <td style="color:var(--muted); font-size:13px;"><%= date %></td>
            </tr>
            <% } %>
          </tbody>
        </table>
      </div>
    <% } %>
  <% } else { %>
    <div class="alert alert-info">👆 Select an account above to view transactions.</div>
  <% } %>
</div>
</body>
</html>
