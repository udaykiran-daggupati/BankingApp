<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer, com.banking.model.BankAccount, com.banking.dao.BankingDAO, java.util.List" %>
<%
  Customer customer = (Customer) session.getAttribute("customer");
  if (customer == null) { response.sendRedirect("login.html"); return; }
  BankingDAO dao = new BankingDAO();
  List<BankAccount> accounts = dao.getAccountsByCustomer(customer.getCustId());
  String err = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Fund Transfer — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .transfer-wrap { display:grid; grid-template-columns:1fr 380px; gap:28px; }
  .step-indicator { display:flex; gap:0; margin-bottom:28px; }
  .step { flex:1; text-align:center; padding:12px; font-size:12px; color:var(--muted); border-bottom:2px solid rgba(255,255,255,0.08); }
  .step.active { color:var(--gold); border-bottom-color:var(--gold); }
  .summary-box {
    background: rgba(201,168,76,0.06);
    border:1px solid rgba(201,168,76,0.2);
    border-radius:10px;
    padding:20px;
  }
  .summary-row { display:flex; justify-content:space-between; padding:10px 0; border-bottom:1px solid rgba(255,255,255,0.05); font-size:14px; }
  .summary-row:last-child { border:none; }
  .summary-row .label { color:var(--muted); }
  .summary-row .value { color:var(--white); font-weight:500; }
  @media(max-width:860px){ .transfer-wrap { grid-template-columns:1fr; } }
</style>
</head>
<body>

<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY <span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp">Dashboard</a>
    <a href="transfer.jsp" class="active">Transfer</a>
    <a href="loan.jsp">Loans</a>
    <a href="history.jsp">History</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="page-title">Fund Transfer</div>
  <div class="page-subtitle">Transfer money securely to any UDAY  Bank account</div>

  <% if (err != null) { %><div class="alert alert-danger">⚠ <%= err %></div><% } %>

  <div class="transfer-wrap">
    <!-- Transfer Form -->
    <div class="card">
      <form action="transfer" method="post" id="tForm">
        <div class="form-group">
          <label>From Account</label>
          <select name="fromAccId" class="form-control" id="fromAcc" required onchange="updateBalance()">
            <option value="">— Select your account —</option>
            <% for (BankAccount acc : accounts) { %>
              <option value="<%= acc.getAccId() %>"
                      data-balance="<%= acc.getBalance() %>"
                      data-type="<%= acc.getAccType() %>">
                <%= acc.getAccType() %> — <%= acc.getAccNumber() %> (₹<%= String.format("%,.2f", acc.getBalance()) %>)
              </option>
            <% } %>
          </select>
        </div>

        <div class="form-group">
          <label>Receiver Account ID</label>
          <input type="number" name="toAccId" class="form-control" placeholder="Enter receiver's account ID" required
                 oninput="updateSummary()">
        </div>

        <div class="form-group">
          <label>Transfer Amount (₹)</label>
          <input type="number" name="amount" id="amount" class="form-control"
                 placeholder="Enter amount" min="1" step="0.01" required oninput="updateSummary()">
        </div>

        <div class="form-group">
          <label>Transaction PIN</label>
          <input type="password" name="pin" class="form-control" placeholder="4-digit PIN"
                 maxlength="4" pattern="\d{4}" required>
        </div>

        <div style="background:rgba(245,54,92,0.06); border:1px solid rgba(245,54,92,0.2); border-radius:8px; padding:14px; margin-bottom:20px; font-size:13px; color:#f5365c;">
          ⚠ Once transferred, transactions cannot be reversed. Verify all details carefully.
        </div>

        <button type="submit" class="btn btn-primary">Transfer Now</button>
      </form>
    </div>

    <!-- Summary Panel -->
    <div>
      <div class="card card-gold" style="margin-bottom:20px">
        <div style="font-size:12px; color:var(--gold); letter-spacing:1px; text-transform:uppercase; margin-bottom:14px">Transfer Summary</div>
        <div class="summary-box">
          <div class="summary-row">
            <span class="label">From Account</span>
            <span class="value" id="s-from">—</span>
          </div>
          <div class="summary-row">
            <span class="label">Available Balance</span>
            <span class="value" id="s-bal">—</span>
          </div>
          <div class="summary-row">
            <span class="label">Transfer Amount</span>
            <span class="value" id="s-amt" style="color:var(--gold)">₹ 0.00</span>
          </div>
          <div class="summary-row">
            <span class="label">After Transfer</span>
            <span class="value" id="s-after">—</span>
          </div>
        </div>
      </div>

      <div class="card">
        <div style="font-size:13px; font-weight:600; margin-bottom:12px;">Transfer Guidelines</div>
        <ul style="list-style:none; font-size:13px; color:var(--muted); line-height:2.2;">
          <li>✦ Daily limit: ₹1,00,000</li>
          <li>✦ Minimum transfer: ₹1</li>
          <li>✦ Instant credit to receiver</li>
          <li>✦ PIN required for security</li>
          <li>✦ Only ACTIVE accounts accepted</li>
        </ul>
      </div>
    </div>
  </div>
</div>

<script>
  let curBalance = 0;
  function updateBalance() {
    const sel = document.getElementById('fromAcc');
    const opt = sel.options[sel.selectedIndex];
    curBalance = parseFloat(opt.dataset.balance) || 0;
    document.getElementById('s-from').textContent = opt.dataset.type || '—';
    document.getElementById('s-bal').textContent = '₹' + curBalance.toLocaleString('en-IN', {minimumFractionDigits:2});
    updateSummary();
  }
  function updateSummary() {
    const amt = parseFloat(document.getElementById('amount').value) || 0;
    document.getElementById('s-amt').textContent = '₹' + amt.toLocaleString('en-IN', {minimumFractionDigits:2});
    const after = curBalance - amt;
    document.getElementById('s-after').textContent = after >= 0
      ? '₹' + after.toLocaleString('en-IN', {minimumFractionDigits:2})
      : '⚠ Insufficient';
    document.getElementById('s-after').style.color = after >= 0 ? 'var(--success)' : 'var(--danger)';
  }
</script>
</body>
</html>
