
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>

<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<!DOCTYPE html>
<html>

<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <%@ include file="../includes/admin_header.jspf" %>

    <main class="container">

        <h1>Dashboard overview</h1>

        <div class="grid">

            <!-- Total Revenue -->
            <div class="card">

                <p class="muted">Total revenue</p>

                <div class="stats">
                    ₹<%
                        try (
                            Connection c = getConnection();
                            Statement s = c.createStatement();
                            ResultSet r = s.executeQuery(
                                "SELECT COALESCE(SUM(total_amount),0) " +
                                "FROM bookings WHERE payment_status='PAID'"
                            )
                        ) {
                            r.next();
                            out.print(r.getBigDecimal(1));
                        }
                    %>
                </div>

            </div>

            <!-- Total Flights -->
            <div class="card">

                <p class="muted">Total flights</p>

                <div class="stats">
                    <%
                        try (
                            Connection c = getConnection();
                            Statement s = c.createStatement();
                            ResultSet r = s.executeQuery(
                                "SELECT COUNT(*) FROM flights"
                            )
                        ) {
                            r.next();
                            out.print(r.getInt(1));
                        }
                    %>
                </div>

            </div>

            <!-- Total Bookings -->
            <div class="card">

                <p class="muted">Total bookings</p>

                <div class="stats">
                    <%
                        try (
                            Connection c = getConnection();
                            Statement s = c.createStatement();
                            ResultSet r = s.executeQuery(
                                "SELECT COUNT(*) FROM bookings"
                            )
                        ) {
                            r.next();
                            out.print(r.getInt(1));
                        }
                    %>
                </div>

            </div>

        </div>

        <!-- Recent Bookings -->
        <div class="panel">

            <h2>Recent bookings</h2>

            <table>

                <tr>
                    <th>PNR</th>
                    <th>Flight</th>
                    <th>Amount</th>
                    <th>Status</th>
                </tr>

                <%
                    try (
                        Connection c = getConnection();
                        Statement s = c.createStatement();
                        ResultSet r = s.executeQuery(
                            "SELECT b.pnr, f.flight_no, b.total_amount, b.booking_status " +
                            "FROM bookings b " +
                            "JOIN flights f ON b.flight_id=f.flight_id " +
                            "ORDER BY b.booking_date DESC LIMIT 8"
                        )
                    ) {
                        while (r.next()) {
                %>

                <tr>
                    <td><%= esc(r.getString(1)) %></td>

                    <td><%= esc(r.getString(2)) %></td>

                    <td>₹<%= r.getBigDecimal(3) %></td>

                    <td><%= esc(r.getString(4)) %></td>
                </tr>

                <%
                        }
                    }
                %>

            </table>

        </div>

    </main>

</body>
</html>
