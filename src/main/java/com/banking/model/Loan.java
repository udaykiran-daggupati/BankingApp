package com.banking.model;

public class Loan {
    private int    loanId;
    private int    accId;
    private String loanType;
    private double loanAmount;
    private int    durationMonths;
    private double interestRate;
    private double emiAmount;
    private String applyDate;
    private String status;

    public Loan() {}

    // Getters & Setters
    public int    getLoanId()                      { return loanId; }
    public void   setLoanId(int loanId)            { this.loanId = loanId; }
    public int    getAccId()                       { return accId; }
    public void   setAccId(int accId)              { this.accId = accId; }
    public String getLoanType()                    { return loanType; }
    public void   setLoanType(String loanType)     { this.loanType = loanType; }
    public double getLoanAmount()                  { return loanAmount; }
    public void   setLoanAmount(double loanAmount) { this.loanAmount = loanAmount; }
    public int    getDurationMonths()              { return durationMonths; }
    public void   setDurationMonths(int d)         { this.durationMonths = d; }
    public double getInterestRate()                { return interestRate; }
    public void   setInterestRate(double r)        { this.interestRate = r; }
    public double getEmiAmount()                   { return emiAmount; }
    public void   setEmiAmount(double emiAmount)   { this.emiAmount = emiAmount; }
    public String getApplyDate()                   { return applyDate; }
    public void   setApplyDate(String applyDate)   { this.applyDate = applyDate; }
    public String getStatus()                      { return status; }
    public void   setStatus(String status)         { this.status = status; }

    /** EMI = P * r * (1+r)^n / ((1+r)^n - 1) */
    public static double calculateEMI(double principal, double annualRate, int months) {
        double r = annualRate / 12 / 100;
        if (r == 0) return principal / months;
        return principal * r * Math.pow(1 + r, months) / (Math.pow(1 + r, months) - 1);
    }
}
