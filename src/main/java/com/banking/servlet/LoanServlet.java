package com.banking.servlet;

import com.banking.dao.BankingDAO;
import com.banking.model.Loan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/applyLoan")
public class LoanServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("custId") == null) {
            resp.sendRedirect("login.html"); return;
        }
        int    accId     = Integer.parseInt(req.getParameter("accId"));
        String loanType  = req.getParameter("loanType");
        double loanAmt   = Double.parseDouble(req.getParameter("loanAmount"));
        int    duration  = Integer.parseInt(req.getParameter("duration"));
        double rate      = Double.parseDouble(req.getParameter("interestRate"));
        String date      = req.getParameter("applyDate");

        double emi = Loan.calculateEMI(loanAmt, rate, duration);

        Loan loan = new Loan();
        loan.setAccId(accId);
        loan.setLoanType(loanType);
        loan.setLoanAmount(loanAmt);
        loan.setDurationMonths(duration);
        loan.setInterestRate(rate);
        loan.setEmiAmount(emi);
        loan.setApplyDate(date);

        BankingDAO dao = new BankingDAO();
        boolean ok = dao.applyLoan(loan);

        if (ok) {
            session.setAttribute("loanEmi", String.format("%.2f", emi));
            session.setAttribute("loanType", loanType);
            session.setAttribute("loanAmt", loanAmt);
            resp.sendRedirect("loanSuccess.jsp");
        } else {
            resp.sendRedirect("loan.jsp?error=Loan+application+failed");
        }
    }
}
