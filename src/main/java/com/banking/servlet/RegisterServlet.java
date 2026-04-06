package com.banking.servlet;

import com.banking.dao.BankingDAO;
import com.banking.model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            String name     = req.getParameter("name");
            String email    = req.getParameter("email");
            String password = req.getParameter("password");
            String phone    = req.getParameter("phone");
            String address  = req.getParameter("address");

            // ✅ Validation
            if (name == null || email == null || password == null || phone == null ||
                name.isBlank() || email.isBlank() || password.isBlank() || phone.isBlank()) {

                resp.sendRedirect("register.html?error=All+fields+are+required");
                return;
            }

            long phoneNumber;
            try {
                phoneNumber = Long.parseLong(phone.trim());
            } catch (Exception e) {
                resp.sendRedirect("register.html?error=Invalid+phone");
                return;
            }

            Customer c = new Customer(
                    name.trim(),
                    email.trim().toLowerCase(),
                    password.trim(),
                    phoneNumber,
                    address != null ? address.trim() : ""
            );

            BankingDAO dao = new BankingDAO();
            String result = dao.registerCustomer(c);

            if ("SUCCESS".equals(result)) {
                resp.sendRedirect("login.html?msg=Registration+successful");

            } else if ("EMAIL_EXISTS".equals(result)) {
                resp.sendRedirect("register.html?error=Email+already+exists");

            } else {
                resp.sendRedirect("register.html?error=Something+went+wrong");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("register.html?error=Server+error");
        }
    }
}