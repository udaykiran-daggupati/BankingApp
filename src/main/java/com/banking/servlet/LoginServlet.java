package com.banking.servlet;

import com.banking.dao.BankingDAO;
import com.banking.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email");
        String password = req.getParameter("password");

        // ✅ null safety + trim
        if (email == null || password == null) {
            resp.sendRedirect("login.html?error=Invalid+input");
            return;
        }

        email = email.trim().toLowerCase();
        password = password.trim();

        BankingDAO dao = new BankingDAO();
        Customer customer = dao.login(email, password);

        if (customer != null) {
            HttpSession session = req.getSession(true);
            session.setAttribute("customer", customer);
            session.setAttribute("custId", customer.getCustId());
            session.setAttribute("custName", customer.getName());

            resp.sendRedirect("dashboard.jsp");
        } else {
            resp.sendRedirect("login.html?error=Invalid+email+or+password");
        }
    }
}