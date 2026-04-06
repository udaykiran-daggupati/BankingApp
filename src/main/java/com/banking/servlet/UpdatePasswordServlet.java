package com.banking.servlet;

import com.banking.dao.BankingDAO;
import com.banking.model.Customer;   // ✅ IMPORTANT IMPORT

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/updatePassword")
public class UpdatePasswordServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("custId") == null) {
            resp.sendRedirect("login.html");
            return;
        }

        int custId = (int) session.getAttribute("custId");

        BankingDAO dao = new BankingDAO();
        Customer c = dao.getCustomerById(custId);

        if (c == null) {
            resp.sendRedirect("login.html");
            return;
        }

        String oldPass = req.getParameter("oldPassword");
        String newPass = req.getParameter("newPassword");

        // ✅ Validation
        if (oldPass == null || newPass == null ||
            oldPass.isBlank() || newPass.isBlank()) {

            resp.sendRedirect("updatePassword.jsp?error=All+fields+required");
            return;
        }

        oldPass = oldPass.trim();
        newPass = newPass.trim();

        boolean ok = dao.updatePassword(c.getEmail(), oldPass, newPass);

        if (ok) {
            resp.sendRedirect("dashboard.jsp?msg=Password+updated+successfully!");
        } else {
            resp.sendRedirect("updatePassword.jsp?error=Old+password+incorrect");
        }
    }
}