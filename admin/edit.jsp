<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<%
int id = Integer.parseInt(request.getParameter("id"));
String message = "";

if("POST".equalsIgnoreCase(request.getMethod())) {
    try(Connection c = getConnection();
        PreparedStatement p = c.prepareStatement(
            "UPDATE flights SET airline=?, flight_no=?, origin=?, destination=?, departure_date=?, economy_price=?, second_price=?, business_price=?, first_price=?, economy_total=?, second_total=?, business_total=?, first_total=? WHERE flight_id=?"
        )) {

        p.setString(1, request.getParameter("airline"));
        p.setString(2, request.getParameter("flight_no"));
        p.setString(3, request.getParameter("origin"));
        p.setString(4, request.getParameter("destination"));
p.setDate(5, java.sql.Date.valueOf(request.getParameter("departure_date")));        p.setBigDecimal(6, new java.math.BigDecimal(request.getParameter("economy_price")));
        p.setBigDecimal(7, new java.math.BigDecimal(request.getParameter("second_price")));
        p.setBigDecimal(8, new java.math.BigDecimal(request.getParameter("business_price")));
        p.setBigDecimal(9, new java.math.BigDecimal(request.getParameter("first_price")));
        p.setInt(10, Integer.parseInt(request.getParameter("economy_total")));
        p.setInt(11, Integer.parseInt(request.getParameter("second_total")));
        p.setInt(12, Integer.parseInt(request.getParameter("business_total")));
        p.setInt(13, Integer.parseInt(request.getParameter("first_total")));
        p.setInt(14, id);

        p.executeUpdate();

        response.sendRedirect("flights.jsp");
        return;

    } catch(Exception e) {
        message = "Unable to update flight: " + e.getMessage();
    }
}

String airline = "";
String flightNo = "";
String origin = "";
String destination = "";
String departureDate = "";
String economyPrice = "";
String secondPrice = "";
String businessPrice = "";
String firstPrice = "";
int economyTotal = 0;
int secondTotal = 0;
int businessTotal = 0;
int firstTotal = 0;

try(Connection c = getConnection();
    PreparedStatement p = c.prepareStatement("SELECT * FROM flights WHERE flight_id=?")) {

    p.setInt(1, id);

    try(ResultSet r = p.executeQuery()) {
        if(r.next()) {
            airline = r.getString("airline");
            flightNo = r.getString("flight_no");
            origin = r.getString("origin");
            destination = r.getString("destination");
            departureDate = r.getString("departure_date");
            economyPrice = r.getString("economy_price");
            secondPrice = r.getString("second_price");
            businessPrice = r.getString("business_price");
            firstPrice = r.getString("first_price");
            economyTotal = r.getInt("economy_total");
            secondTotal = r.getInt("second_total");
            businessTotal = r.getInt("business_total");
            firstTotal = r.getInt("first_total");
        } else {
            response.sendRedirect("flights.jsp");
            return;
        }
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Edit Flight</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>

<%@ include file="../includes/admin_header.jspf" %>

<main class="container">
    <h1>Edit Flight Details</h1>

    <div class="panel">

        <p style="color:red;"><%=esc(message)%></p>

        <form method="post">

            <label>Airline Name</label>
            <input type="text" name="airline" value="<%=esc(airline)%>" required>

            <label>Flight Number</label>
            <input type="text" name="flight_no" value="<%=esc(flightNo)%>" required>

            <label>Origin</label>
            <input type="text" name="origin" value="<%=esc(origin)%>" required>

            <label>Destination</label>
            <input type="text" name="destination" value="<%=esc(destination)%>" required>

            <label>Departure Date</label>
            <input type="date" name="departure_date" value="<%=departureDate%>" required>

            <h3>Ticket Prices</h3>

            <label>Economy Price</label>
            <input type="number" step="0.01" min="0" name="economy_price" value="<%=economyPrice%>" required>

            <label>Second Class Price</label>
            <input type="number" step="0.01" min="0" name="second_price" value="<%=secondPrice%>" required>

            <label>Business Price</label>
            <input type="number" step="0.01" min="0" name="business_price" value="<%=businessPrice%>" required>

            <label>First Class Price</label>
            <input type="number" step="0.01" min="0" name="first_price" value="<%=firstPrice%>" required>

            <h3>Available Seats</h3>

            <label>Economy Seats</label>
            <input type="number" min="0" name="economy_total" value="<%=economyTotal%>" required>

            <label>Second Class Seats</label>
            <input type="number" min="0" name="second_total" value="<%=secondTotal%>" required>

            <label>Business Seats</label>
            <input type="number" min="0" name="business_total" value="<%=businessTotal%>" required>

            <label>First Class Seats</label>
            <input type="number" min="0" name="first_total" value="<%=firstTotal%>" required>

            <br><br>

            <button type="submit">Update Flight</button>
            <a href="flights.jsp">Cancel</a>

        </form>
    </div>
</main>

</body>
</html>
