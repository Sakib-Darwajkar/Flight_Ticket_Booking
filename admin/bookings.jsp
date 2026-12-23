
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>

<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<!DOCTYPE html>
<html>

<head>
    <title>All Bookings</title>
    <link rel="stylesheet" href="../css/style.css">

    <style>
        table {
            width: 100%;
            border-collapse: collapse;
            border: 1px solid #555;
        }

        th, td {
            border: 1px solid #777;
            padding: 12px;
            text-align: center;
        }

        th {
            background-color: #243447;
            color: white;
        }

        tr:nth-child(even) {
            background-color: #f2f2f2;
        }

        tr:hover {
            background-color: #e6eef7;
        }
    </style>
</head>

<body>

    <%@ include file="../includes/admin_header.jspf" %>

    <main class="container">

        <h1>Bookings Management</h1>

        <div class="panel">

            <table>
                <tr>
                    <th>Sr. No.</th>
                    <th>PNR</th>
                    <th>Passenger Account</th>
                    <th>Flight</th>
                    <th>Travel Class</th>
                    <th>Amount</th>
                    <th>Booking Date</th>
                    <th>Status</th>
                </tr>

                <%
                    String sql = "SELECT b.*, p.full_name, f.flight_no " +
                                 "FROM bookings b " +
                                 "JOIN passengers p ON b.passenger_id = p.passenger_id " +
                                 "JOIN flights f ON b.flight_id = f.flight_id " +
                                 "ORDER BY b.booking_date DESC";

                    int srNo = 1;

                    try (
                        Connection c = getConnection();
                        Statement s = c.createStatement();
                        ResultSet r = s.executeQuery(sql)
                    ) {
                        while (r.next()) {
                %>

                <tr>
                    <td><%= srNo++ %></td>
                    <td><%= esc(r.getString("pnr")) %></td>
                    <td><%= esc(r.getString("full_name")) %></td>
                    <td><%= esc(r.getString("flight_no")) %></td>
                    <td><%= esc(r.getString("travel_class")) %></td>
                    <td>₹<%= r.getBigDecimal("total_amount") %></td>
                    <td><%= esc(r.getString("booking_date")) %></td>
                    <td><%= esc(r.getString("booking_status")) %></td>
                </tr>

                <%
                        }
                    } catch (Exception e) {
                        application.log("Error loading bookings", e);
                        out.println("<tr><td colspan='8'>Unable to load bookings.</td></tr>");
                    }
                %>

            </table>

        </div>

    </main>

</body>
</html>
