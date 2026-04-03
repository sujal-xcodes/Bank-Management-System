<%@ page import="DBConnection.DBConnection" %>
<%@ page import="Entity.User" %>
<%@ page import="javax.servlet.*, javax.servlet.http.*" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Session Check
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("index.html");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Transaction History</title>
    <link rel="stylesheet" href="style.css" />

    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f5f6fa;
            margin: 0;
            padding: 0;
        }
        h2 {
            color: #0078d7;
            text-align: center;
            margin-top: 20px;
        }
        .container {
            width: 90%;
            margin: auto;
            margin-top: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 8px;
            overflow: hidden;
        }
        th, td {
            padding: 12px;
            text-align: center;
            border-bottom: 1px solid #e0e0e0;
        }
        th {
            background-color: #0078d7;
            color: white;
            font-size: 15px;
        }
        tr:hover {
            background-color: #f1f1f1;
        }
        .status-success {
            color: green;
            font-weight: bold;
        }
        .status-failed {
            color: red;
            font-weight: bold;
        }
        .credit {
            color: green;
            font-weight: bold;
        }
        .debit {
            color: red;
            font-weight: bold;
        }
        .back {
            display: inline-block;
            margin-top: 20px;
            text-decoration: none;
            background: #0078d7;
            color: white;
            padding: 10px 15px;
            border-radius: 6px;
        }
        .back:hover {
            background: #005fa3;
        }
    </style>
</head>

<body>

<header class="navbar">
    <div class="container">
        <h1 class="logo">💳 SecureBank</h1>
        <nav>
            <ul>
                <li><a href="dashboard.jsp">Dashboard</a></li>
                <li><a href="Transaction.jsp" class="active">Transactions</a></li>
                <li><a href="profile.jsp">Profile</a></li>
                <li><a href="SendMoney.jsp">Send Money</a></li>
                <li><a href="ApplyLoan.jsp">Apply Loan</a></li>
                <li><a href="logout" class="logout-btn">Logout</a></li>
            </ul>
        </nav>
    </div>
</header>

<h2>Your Transactions</h2>

<div class="container">

    <table>
        <tr>
            <th>Transaction ID</th>
            <th>Date</th>
            <th>Description</th>
            <th>Type</th>
            <th>Amount (₹)</th>
            <th>Status</th>
        </tr>

        <%
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                conn = DBConnection.getConnection();

                String sql = "SELECT TXN_ID, TXN_DATE, DESCRIPTION, TXN_TYPE, AMOUNT, STATUS " +
                             "FROM BANK_TRANSACTIONS WHERE SENDER_ACCOUNT = ? ORDER BY TXN_DATE DESC";

                ps = conn.prepareStatement(sql);
                ps.setString(1, user.getAccountNumber());
                rs = ps.executeQuery();

                boolean hasData = false;

                while (rs.next()) {
                    hasData = true;

                    String type = rs.getString("TXN_TYPE");
                    String status = rs.getString("STATUS");
                    double amt = rs.getDouble("AMOUNT");

                    String amountClass = type.equalsIgnoreCase("Credit") ? "credit" : "debit";
                    String statusClass = status.equalsIgnoreCase("SUCCESS") ? "status-success" : "status-failed";
        %>

        <tr>
            <td><%= rs.getInt("TXN_ID") %></td>
            <td><%= rs.getTimestamp("TXN_DATE") %></td>
            <td><%= rs.getString("DESCRIPTION") %></td>
            <td><%= type %></td>
            <td class="<%= amountClass %>">₹ <%= amt %></td>
            <td class="<%= statusClass %>"><%= status %></td>
        </tr>

        <%
                }

                if (!hasData) {
        %>
            <tr>
                <td colspan="6" style="padding: 20px; color: gray;">No transactions found</td>
            </tr>
        <%
                }
            } catch (Exception e) {
        %>
            <tr>
                <td colspan="6" style="color:red; padding: 15px;">Error fetching transactions: <%= e.getMessage() %></td>
            </tr>
        <%
            } finally {
                if (rs != null) try { rs.close(); } catch (Exception e) {}
                if (ps != null) try { ps.close(); } catch (Exception e) {}
                if (conn != null) try { conn.close(); } catch (Exception e) {}
            }
        %>
    </table>

    <a href="dashboard.jsp" class="back">⬅ Back to Dashboard</a>
</div>

</body>
</html>
