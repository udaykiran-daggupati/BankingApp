<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.banking.model.Customer, com.banking.model.BankAccount, com.banking.model.Loan, com.banking.dao.BankingDAO, java.util.List" %>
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
<title>Loan Application — UDAY Bank</title>
<link rel="stylesheet" href="css/style.css">
<style>
  .loan-layout { display:grid; grid-template-columns:1fr 360px; gap:28px; }
  .loan-types { display:grid; grid-template-columns:repeat(3,1fr); gap:12px; margin-bottom:24px; }
  .loan-type-opt {
    border:1px solid rgba(255,255,255,0.08); border-radius:10px;
    padding:16px 12px; text-align:center; cursor:pointer; transition:all 0.2s;
    position:relative;
  }
  .loan-type-opt input { position:absolute; opacity:0; }
  .loan-type-opt:has(input:checked) { border-color:var(--gold); background:var(--gold-dim); }
  .loan-type-opt .l-icon { font-size:26px; display:block; margin-bottom:8px; }
  .loan-type-opt .l-name { font-size:13px; font-weight:600; }
  .loan-type-opt .l-rate { font-size:11px; color:var(--muted); margin-top:4px; }
  .emi-display {
    background: linear-gradient(135deg, rgba(201,168,76,0.15), rgba(201,168,76,0.05));
    border:1px solid rgba(201,168,76,0.3); border-radius:12px; padding:24px; text-align:center;
    margin-bottom:16px;
  }
  .emi-display .emi-label { font-size:12px; color:var(--muted); letter-spacing:1px; text-transform:uppercase; }
  .emi-display .emi-value {
    font-family:'Cormorant Garamond', serif;
    font-size:42px; color:var(--gold); font-weight:600; margin:10px 0;
  }
  .emi-display .emi-note { font-size:12px; color:var(--muted); }
  @media(max-width:900px){ .loan-layout{ grid-template-columns:1fr; } .loan-types{ grid-template-columns:repeat(2,1fr); } }
</style>
</head>
<body>

<nav class="navbar">
  <a href="dashboard.jsp" class="nav-logo">UDAY<span>BANK</span></a>
  <div class="nav-links">
    <a href="dashboard.jsp">Dashboard</a>
    <a href="transfer.jsp">Transfer</a>
    <a href="loan.jsp" class="active">Loans</a>
    <a href="history.jsp">History</a>
  </div>
  <div class="nav-user">
    <div class="avatar"><%= customer.getName().charAt(0) %></div>
    <a href="logout" class="btn-logout">Sign Out</a>
  </div>
</nav>

<div class="page-wrapper">
  <div class="page-title">Loan Application</div>
  <div class="page-subtitle">Apply for a loan and get funds credited instantly to your account</div>

  <% if (err != null) { %><div class="alert alert-danger">⚠ <%= err %></div><% } %>

  <div class="loan-layout">
    <!-- Left: Form -->
    <div class="card">
      <form action="applyLoan" method="post" id="loanForm">

        <!-- Loan Type -->
        <div style="font-size:13px;color:var(--muted);margin-bottom:12px;font-weight:600;text-transform:uppercase;letter-spacing:1px;">Choose Loan Type</div>
        <div class="loan-types">
          <label class="loan-type-opt">
            <input type="radio" name="loanType" value="HOME" checked onchange="setRate(6.9)">
            <span class="l-icon">🏠</span>
            <div class="l-name">Home Loan</div>
            <div class="l-rate">@ 6.9% p.a.</div>
          </label>
          <label class="loan-type-opt">
            <input type="radio" name="loanType" value="CAR" onchange="setRate(7.5)">
            <span class="l-icon">🚗</span>
            <div class="l-name">Car Loan</div>
            <div class="l-rate">@ 7.5% p.a.</div>
          </label>
          <label class="loan-type-opt">
            <input type="radio" name="loanType" value="PERSONAL" onchange="setRate(10.5)">
            <span class="l-icon">👤</span>
            <div class="l-name">Personal Loan</div>
            <div class="l-rate">@ 10.5% p.a.</div>
          </label>
          <label class="loan-type-opt">
            <input type="radio" name="loanType" value="EDUCATION" onchange="setRate(8.0)">
            <span class="l-icon">🎓</span>
            <div class="l-name">Education Loan</div>
            <div class="l-rate">@ 8.0% p.a.</div>
          </label>
          <label class="loan-type-opt">
            <input type="radio" name="loanType" value="BUSINESS" onchange="setRate(9.0)">
            <span class="l-icon">💼</span>
            <div class="l-name">Business Loan</div>
            <div class="l-rate">@ 9.0% p.a.</div>
          </label>
        </div>

        <div class="form-group">
          <label>Credit to Account</label>
          <select name="accId" class="form-control" required>
            <option value="">— Select account —</option>
            <% for (BankAccount acc : accounts) { %>
              <option value="<%= acc.getAccId() %>">
                <%= acc.getAccType() %> — <%= acc.getAccNumber() %>
              </option>
            <% } %>
          </select>
        </div>

        <div class="grid-2">
          <div class="form-group">
            <label>Loan Amount (₹)</label>
            <input type="number" name="loanAmount" id="loanAmt" class="form-control"
                   placeholder="e.g. 500000" min="10000" required oninput="calcEMI()">
          </div>
          <div class="form-group">
            <label>Duration (Months)</label>
            <input type="number" name="duration" id="duration" class="form-control"
                   placeholder="e.g. 60" min="6" max="360" required oninput="calcEMI()">
          </div>
        </div>

        <div class="form-group">
          <label>Interest Rate (% p.a.)</label>
          <input type="number" name="interestRate" id="irate" class="form-control"
                 value="6.9" step="0.1" min="1" max="30" required oninput="calcEMI()">
        </div>

        <div class="form-group">
          <label>Application Date</label>
          <input type="date" name="applyDate" class="form-control" required
                 value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
        </div>

        <button type="submit" class="btn btn-primary">Apply for Loan</button>
      </form>
    </div>

    <!-- Right: EMI Calculator -->
    <div>
      <div class="card" style="margin-bottom:20px">
        <div style="font-size:13px; font-weight:600; margin-bottom:16px; color:var(--muted); text-transform:uppercase; letter-spacing:1px;">EMI Calculator</div>

        <div class="emi-display">
          <div class="emi-label">Monthly EMI</div>
          <div class="emi-value" id="emiVal">₹ 0</div>
          <div class="emi-note">Estimated monthly installment</div>
        </div>

        <div style="font-size:13px;">
          <div style="display:flex; justify-content:space-between; padding:10px 0; border-bottom:1px solid rgba(255,255,255,0.05);">
            <span style="color:var(--muted)">Principal</span>
            <span id="c-principal">₹ 0</span>
          </div>
          <div style="display:flex; justify-content:space-between; padding:10px 0; border-bottom:1px solid rgba(255,255,255,0.05);">
            <span style="color:var(--muted)">Total Interest</span>
            <span id="c-interest" style="color:var(--danger)">₹ 0</span>
          </div>
          <div style="display:flex; justify-content:space-between; padding:10px 0;">
            <span style="color:var(--muted)">Total Payment</span>
            <span id="c-total" style="color:var(--gold); font-weight:600;">₹ 0</span>
          </div>
        </div>
      </div>

      <div class="card">
        <div style="font-size:13px; font-weight:600; margin-bottom:12px;">Loan Rates</div>
        <table style="width:100%; font-size:13px; border-collapse:collapse;">
          <tr style="border-bottom:1px solid rgba(255,255,255,0.05)">
            <td style="padding:8px 0; color:var(--muted)">🏠 Home Loan</td>
            <td style="text-align:right; color:var(--gold)">6.9%</td>
          </tr>
          <tr style="border-bottom:1px solid rgba(255,255,255,0.05)">
            <td style="padding:8px 0; color:var(--muted)">🚗 Car Loan</td>
            <td style="text-align:right; color:var(--gold)">7.5%</td>
          </tr>
          <tr style="border-bottom:1px solid rgba(255,255,255,0.05)">
            <td style="padding:8px 0; color:var(--muted)">🎓 Education</td>
            <td style="text-align:right; color:var(--gold)">8.0%</td>
          </tr>
          <tr style="border-bottom:1px solid rgba(255,255,255,0.05)">
            <td style="padding:8px 0; color:var(--muted)">💼 Business</td>
            <td style="text-align:right; color:var(--gold)">9.0%</td>
          </tr>
          <tr>
            <td style="padding:8px 0; color:var(--muted)">👤 Personal</td>
            <td style="text-align:right; color:var(--gold)">10.5%</td>
          </tr>
        </table>
      </div>
    </div>
  </div>
</div>

<script>
  function fmt(n) { return '₹ ' + n.toLocaleString('en-IN', {minimumFractionDigits:2, maximumFractionDigits:2}); }

  function calcEMI() {
    const P = parseFloat(document.getElementById('loanAmt').value) || 0;
    const n = parseInt(document.getElementById('duration').value) || 0;
    const r = (parseFloat(document.getElementById('irate').value) || 0) / 12 / 100;

    let emi = 0;
    if (P > 0 && n > 0 && r > 0) {
      emi = P * r * Math.pow(1+r, n) / (Math.pow(1+r, n) - 1);
    } else if (P > 0 && n > 0) {
      emi = P / n;
    }
    const totalPay = emi * n;
    const totalInt = totalPay - P;

    document.getElementById('emiVal').textContent = fmt(emi);
    document.getElementById('c-principal').textContent = fmt(P);
    document.getElementById('c-interest').textContent = fmt(totalInt);
    document.getElementById('c-total').textContent = fmt(totalPay);
  }

  function setRate(r) {
    document.getElementById('irate').value = r;
    calcEMI();
  }

  // Init
  calcEMI();
</script>
</body>
</html>
