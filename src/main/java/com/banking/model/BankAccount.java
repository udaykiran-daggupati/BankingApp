package com.banking.model;

public class BankAccount {
    private int    accId;
    private String accNumber;
    private String accType;
    private double balance;
    private int    custId;
    private String pin;
    private String status;

    public BankAccount() {}

    // Getters & Setters
    public int    getAccId()               { return accId; }
    public void   setAccId(int accId)      { this.accId = accId; }
    public String getAccNumber()           { return accNumber; }
    public void   setAccNumber(String n)   { this.accNumber = n; }
    public String getAccType()             { return accType; }
    public void   setAccType(String t)     { this.accType = t; }
    public double getBalance()             { return balance; }
    public void   setBalance(double b)     { this.balance = b; }
    public int    getCustId()              { return custId; }
    public void   setCustId(int custId)    { this.custId = custId; }
    public String getPin()                 { return pin; }
    public void   setPin(String pin)       { this.pin = pin; }
    public String getStatus()             { return status; }
    public void   setStatus(String s)     { this.status = s; }
}
