// ─────────────────────────────────────────────────────────────────────────────
// FILE: CreateAccountServlet.java
// ─────────────────────────────────────────────────────────────────────────────
package com.banking.servlet;

import com.banking.dao.BankingDAO;
import com.banking.model.BankAccount;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/createAccount")
public class CreateAccountServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("custId") == null) {
            resp.sendRedirect("login.html");
            return;
        }
        int    custId  = (int) session.getAttribute("custId");
        String accType = req.getParameter("accType");
        String balance = req.getParameter("balance");
        String pin     = req.getParameter("pin");

        BankAccount acc = new BankAccount();
        acc.setCustId(custId);
        acc.setAccType(accType);
        acc.setBalance(Double.parseDouble(balance));
        acc.setPin(pin);

        BankingDAO dao = new BankingDAO();
        boolean ok = dao.createAccount(acc);
        resp.sendRedirect(ok ? "dashboard.jsp?msg=Account+created+successfully!"
                             : "createAccount.html?error=Account+creation+failed");
    }
}
