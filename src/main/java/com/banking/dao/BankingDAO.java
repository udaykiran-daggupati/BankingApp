package com.banking.dao;

import com.banking.model.BankAccount;
import com.banking.model.Customer;
import com.banking.model.Loan;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * BankingDAO - Central Data Access Object
 * Handles ALL database operations for the Banking Application.
 */
public class BankingDAO {

    // ──────────────────────────────────────────────────────────────────
    // CUSTOMER OPERATIONS
    // ──────────────────────────────────────────────────────────────────

    /** Register a new customer */
	public String registerCustomer(Customer c) {

	    String checkSql = "SELECT 1 FROM customer WHERE email = ? LIMIT 1";
	    String insertSql = "INSERT INTO customer(name, email, password, phone, address) VALUES(?,?,?,?,?)";

	    try (Connection conn = DB.getConnection()) {

	        // Check duplicate email
	        PreparedStatement checkPs = conn.prepareStatement(checkSql);
	        checkPs.setString(1, c.getEmail().trim().toLowerCase());
	        ResultSet rs = checkPs.executeQuery();

	        if (rs.next()) {
	            return "EMAIL_EXISTS";
	        }

	        // Insert new customer
	        PreparedStatement ps = conn.prepareStatement(insertSql);
	        ps.setString(1, c.getName().trim());
	        ps.setString(2, c.getEmail().trim().toLowerCase());
	        ps.setString(3, c.getPassword().trim());
	        ps.setLong(4, c.getPhone());
	        ps.setString(5, c.getAddress() != null ? c.getAddress().trim() : "");

	        int rows = ps.executeUpdate();

	        if (rows > 0) {
	            return "SUCCESS";
	        } else {
	            return "FAILED";
	        }

	    } catch (Exception e) {
	        e.printStackTrace();
	        return "ERROR";
	    }
	}

    /** Login - returns Customer object if valid, null otherwise */
	public Customer login(String email, String password) {
	    String sql = "SELECT * FROM customer WHERE email=?";

	    try (Connection conn = DB.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setString(1, email.trim().toLowerCase()); // 🔥 FIX

	        ResultSet rs = ps.executeQuery();

	        if (rs.next()) {
	            String dbPassword = rs.getString("password");

	            if (dbPassword != null && dbPassword.trim().equals(password.trim())) {

	                Customer c = new Customer();
	                c.setCustId(rs.getInt("cust_id"));
	                c.setName(rs.getString("name"));
	                c.setEmail(rs.getString("email"));
	                c.setPhone(rs.getLong("phone"));
	                c.setAddress(rs.getString("address"));

	                return c;
	            }
	        }

	    } catch (Exception e) {
	        e.printStackTrace();
	    }

	    return null;
	}

    /** Get customer by ID */
    public Customer getCustomerById(int custId) {
        String sql = "SELECT * FROM customer WHERE cust_id=?";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, custId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Customer c = new Customer();
                c.setCustId(rs.getInt("cust_id"));
                c.setName(rs.getString("name"));
                c.setEmail(rs.getString("email"));
                c.setPhone(rs.getLong("phone"));
                c.setAddress(rs.getString("address"));
                return c;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ──────────────────────────────────────────────────────────────────
    // BANK ACCOUNT OPERATIONS
    // ──────────────────────────────────────────────────────────────────

    /** Create a new bank account */
    public boolean createAccount(BankAccount acc) {
        String sql = "INSERT INTO bank_account(acc_number, acc_type, balance, cust_id, pin) VALUES(?,?,?,?,?)";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String accNum = "BNK" + System.currentTimeMillis() % 10000000000L;
            ps.setString(1, accNum);
            ps.setString(2, acc.getAccType());
            ps.setDouble(3, acc.getBalance());
            ps.setInt(4, acc.getCustId());
            ps.setString(5, acc.getPin());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Get account by account ID */
    public BankAccount getAccountById(int accId) {
        String sql = "SELECT * FROM bank_account WHERE acc_id=?";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, accId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapAccount(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Get all accounts for a customer */
    public List<BankAccount> getAccountsByCustomer(int custId) {
        List<BankAccount> accounts = new ArrayList<>();
        String sql = "SELECT * FROM bank_account WHERE cust_id=?";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, custId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) accounts.add(mapAccount(rs));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return accounts;
    }
    //update passord
    
    public boolean updatePassword(String email, String oldPass, String newPass) {

        String sql = "UPDATE customer SET password=? WHERE email=? AND password=?";

        try (Connection con = DB.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, newPass.trim());
            ps.setString(2, email.trim().toLowerCase());
            ps.setString(3, oldPass.trim());

            int rows = ps.executeUpdate();

            return rows > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    //

    /** Check balance - validates PIN, returns balance or -1 if invalid */
    public double checkBalance(int accId, String pin) {
        String sql = "SELECT balance FROM bank_account WHERE acc_id=? AND pin=? AND status='ACTIVE'";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, accId);
            ps.setString(2, pin);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble("balance");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    // ──────────────────────────────────────────────────────────────────
    // TRANSFER / TRANSACTION OPERATIONS
    // ──────────────────────────────────────────────────────────────────

    /**
     * Transfer amount between two accounts (transactional).
     * Returns: "SUCCESS", "INVALID_PIN", "INSUFFICIENT_BALANCE", "INVALID_RECEIVER", or "ERROR"
     */
    public String transferAmount(int fromAccId, int toAccId, double amount, String pin) {
        Connection conn = null;
        try {
            conn = DB.getConnection();
            conn.setAutoCommit(false);

            // 1. Validate sender PIN and get balance
            PreparedStatement ps1 = conn.prepareStatement(
                "SELECT balance FROM bank_account WHERE acc_id=? AND pin=? AND status='ACTIVE'"
            );
            ps1.setInt(1, fromAccId);
            ps1.setString(2, pin);
            ResultSet rs1 = ps1.executeQuery();
            if (!rs1.next()) { conn.rollback(); return "INVALID_PIN"; }
            double senderBalance = rs1.getDouble("balance");
            if (senderBalance < amount) { conn.rollback(); return "INSUFFICIENT_BALANCE"; }

            // 2. Validate receiver exists
            PreparedStatement ps2 = conn.prepareStatement(
                "SELECT acc_id FROM bank_account WHERE acc_id=? AND status='ACTIVE'"
            );
            ps2.setInt(1, toAccId);
            ResultSet rs2 = ps2.executeQuery();
            if (!rs2.next()) { conn.rollback(); return "INVALID_RECEIVER"; }

            // 3. Deduct from sender
            PreparedStatement ps3 = conn.prepareStatement(
                "UPDATE bank_account SET balance = balance - ? WHERE acc_id=?"
            );
            ps3.setDouble(1, amount);
            ps3.setInt(2, fromAccId);
            ps3.executeUpdate();

            // 4. Add to receiver
            PreparedStatement ps4 = conn.prepareStatement(
                "UPDATE bank_account SET balance = balance + ? WHERE acc_id=?"
            );
            ps4.setDouble(1, amount);
            ps4.setInt(2, toAccId);
            ps4.executeUpdate();

            // 5. Log transaction
            PreparedStatement ps5 = conn.prepareStatement(
                "INSERT INTO transactions(from_acc, to_acc, txn_type, amount, description) VALUES(?,?,'TRANSFER',?,?)"
            );
            ps5.setInt(1, fromAccId);
            ps5.setInt(2, toAccId);
            ps5.setDouble(3, amount);
            ps5.setString(4, "Fund transfer from acc#" + fromAccId + " to acc#" + toAccId);
            ps5.executeUpdate();

            conn.commit();
            return "SUCCESS";

        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ignored) {}
            return "ERROR";
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ignored) {}
        }
    }

    /** Get transaction history for an account */
    public List<String[]> getTransactionHistory(int accId) {
        List<String[]> txns = new ArrayList<>();
        String sql = "SELECT txn_type, amount, description, txn_date FROM transactions " +
                     "WHERE from_acc=? OR to_acc=? ORDER BY txn_date DESC LIMIT 20";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, accId);
            ps.setInt(2, accId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                txns.add(new String[]{
                    rs.getString("txn_type"),
                    String.valueOf(rs.getDouble("amount")),
                    rs.getString("description"),
                    rs.getString("txn_date")
                });
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return txns;
    }

    // ──────────────────────────────────────────────────────────────────
    // LOAN OPERATIONS
    // ──────────────────────────────────────────────────────────────────

    /** Apply for a loan - credits amount to account on approval */
    public boolean applyLoan(Loan loan) {
        Connection conn = null;
        try {
            conn = DB.getConnection();
            conn.setAutoCommit(false);

            // Insert loan record
            PreparedStatement ps1 = conn.prepareStatement(
                "INSERT INTO loan(acc_id, loan_type, loan_amount, duration_months, interest_rate, emi_amount, apply_date, status) " +
                "VALUES(?,?,?,?,?,?,?,?)"
            );
            ps1.setInt(1, loan.getAccId());
            ps1.setString(2, loan.getLoanType());
            ps1.setDouble(3, loan.getLoanAmount());
            ps1.setInt(4, loan.getDurationMonths());
            ps1.setDouble(5, loan.getInterestRate());
            ps1.setDouble(6, loan.getEmiAmount());
            ps1.setString(7, loan.getApplyDate());
            ps1.setString(8, "APPROVED");  // Auto-approve for simulation
            ps1.executeUpdate();

            // Credit loan amount to account
            PreparedStatement ps2 = conn.prepareStatement(
                "UPDATE bank_account SET balance = balance + ? WHERE acc_id=?"
            );
            ps2.setDouble(1, loan.getLoanAmount());
            ps2.setInt(2, loan.getAccId());
            ps2.executeUpdate();

            // Log as transaction
            PreparedStatement ps3 = conn.prepareStatement(
                "INSERT INTO transactions(to_acc, txn_type, amount, description) VALUES(?,'LOAN_CREDIT',?,?)"
            );
            ps3.setInt(1, loan.getAccId());
            ps3.setDouble(2, loan.getLoanAmount());
            ps3.setString(3, loan.getLoanType() + " loan credited");
            ps3.executeUpdate();

            conn.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ignored) {}
            return false;
        } finally {
            try { if (conn != null) { conn.setAutoCommit(true); conn.close(); } } catch (Exception ignored) {}
        }
    }

    /** Get loans for an account */
    public List<Loan> getLoansByAccount(int accId) {
        List<Loan> loans = new ArrayList<>();
        String sql = "SELECT * FROM loan WHERE acc_id=? ORDER BY apply_date DESC";
        try (Connection conn = DB.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, accId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Loan l = new Loan();
                l.setLoanId(rs.getInt("loan_id"));
                l.setAccId(rs.getInt("acc_id"));
                l.setLoanType(rs.getString("loan_type"));
                l.setLoanAmount(rs.getDouble("loan_amount"));
                l.setDurationMonths(rs.getInt("duration_months"));
                l.setInterestRate(rs.getDouble("interest_rate"));
                l.setEmiAmount(rs.getDouble("emi_amount"));
                l.setApplyDate(rs.getString("apply_date"));
                l.setStatus(rs.getString("status"));
                loans.add(l);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return loans;
    }

    // ──────────────────────────────────────────────────────────────────
    // UTILITY
    // ──────────────────────────────────────────────────────────────────
    private BankAccount mapAccount(ResultSet rs) throws SQLException {
        BankAccount acc = new BankAccount();
        acc.setAccId(rs.getInt("acc_id"));
        acc.setAccNumber(rs.getString("acc_number"));
        acc.setAccType(rs.getString("acc_type"));
        acc.setBalance(rs.getDouble("balance"));
        acc.setCustId(rs.getInt("cust_id"));
        acc.setPin(rs.getString("pin"));
        acc.setStatus(rs.getString("status"));
        return acc;
    }
}
