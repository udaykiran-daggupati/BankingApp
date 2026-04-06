package com.banking.servlet;

import com.banking.dao.BankingDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/transfer")
public class TransferServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("custId") == null) {
            resp.sendRedirect("login.html"); return;
        }
        int    fromAcc = Integer.parseInt(req.getParameter("fromAccId"));
        int    toAcc   = Integer.parseInt(req.getParameter("toAccId"));
        double amount  = Double.parseDouble(req.getParameter("amount"));
        String pin     = req.getParameter("pin");

        BankingDAO dao = new BankingDAO();
        String result  = dao.transferAmount(fromAcc, toAcc, amount, pin);

        switch (result) {
            case "SUCCESS"             -> resp.sendRedirect("dashboard.jsp?msg=Transfer+successful!");
            case "INVALID_PIN"         -> resp.sendRedirect("transfer.jsp?error=Invalid+PIN");
            case "INSUFFICIENT_BALANCE"-> resp.sendRedirect("transfer.jsp?error=Insufficient+balance");
            case "INVALID_RECEIVER"    -> resp.sendRedirect("transfer.jsp?error=Receiver+account+not+found");
            default                    -> resp.sendRedirect("transfer.jsp?error=Transfer+failed.+Try+again.");
        }
    }
}
