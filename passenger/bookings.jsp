
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/passenger_guard.jspf" %>

<!DOCTYPE html>
<html>
<head>
<title>My Bookings</title>
<link rel="stylesheet" href="../css/style.css">

<style>
.booking-table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 15px;
}

.booking-table th,
.booking-table td {
    border: 1px solid #d5dce5;
    padding: 13px 12px;
    text-align: center;
}

.booking-table th {
    background-color: #123b66;
    color: white;
    font-weight: 600;
}

.booking-table tr:nth-child(even) {
    background-color: #f3f6fa;
}

.booking-table tr:hover {
    background-color: #e8f1fc;
}

.ticket-btn {
    display: inline-block;
    background-color: #007bff;
    color: white;
    padding: 8px 15px;
    border-radius: 5px;
    text-decoration: none;
    font-size: 13px;
    font-weight: 600;
    transition: 0.3s;
}

.ticket-btn:hover {
    background-color: #0056b3;
    color: white;
}
</style>

</head>

<body>

<%@ include file="../includes/header.jspf" %>

<main class="container">

<h1>My Bookings</h1>

<div class="panel">

<table class="booking-table">

<tr>
    <th>PNR</th>
    <th>Passenger Name</th>
    <th>Airline / Flight</th>
    <th>Journey</th>
    <th>Date</th>
    <th>Class</th>
    <th>Amount</th>
    <th>Status</th>
    <th>Ticket</th>
</tr>

<%
try(Connection c = getConnection();

    PreparedStatement p = c.prepareStatement(
        "SELECT b.*, f.airline, f.flight_no, f.origin, " +
        "f.destination, f.departure_date, " +
        "bp.passenger_names " +
        "FROM bookings b " +
        "JOIN flights f ON b.flight_id = f.flight_id " +
        "LEFT JOIN (" +
        "SELECT booking_id, " +
        "GROUP_CONCAT(full_name SEPARATOR ', ') AS passenger_names " +
        "FROM booking_passengers " +
        "GROUP BY booking_id" +
        ") bp ON b.booking_id = bp.booking_id " +
        "WHERE b.passenger_id = ? " +
        "ORDER BY b.booking_date DESC")) {

    p.setInt(1, (Integer)session.getAttribute("passengerId"));

    try(ResultSet r = p.executeQuery()) {

        while(r.next()) {
%>

<tr>

    <td>
        <%=esc(r.getString("pnr"))%>
    </td>

    <td>
        <%=esc(r.getString("passenger_names") != null
            ? r.getString("passenger_names")
            : "N/A")%>
    </td>

    <td>
        <%=esc(r.getString("airline"))%><br>
        <%=esc(r.getString("flight_no"))%>
    </td>

    <td>
        <%=esc(r.getString("origin"))%> →
        <%=esc(r.getString("destination"))%>
    </td>

    <td>
        <%=esc(r.getString("departure_date"))%>
    </td>

    <td>
        <%=esc(r.getString("travel_class"))%>
    </td>

    <td>
        ₹<%=r.getBigDecimal("total_amount")%>
    </td>

    <td>
        <%=esc(r.getString("booking_status"))%>
    </td>

    <td>
        <a class="ticket-btn"
           href="ticket.jsp?pnr=<%=java.net.URLEncoder.encode(r.getString("pnr"), "UTF-8")%>">
           View Ticket
        </a>
    </td>

</tr>

<%
        }
    }
}
%>

</table>

</div>

</main>

</body>
</html>
