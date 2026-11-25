<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<%
if(request.getParameter("delete") != null) {
    try(Connection c = getConnection();
        PreparedStatement p = c.prepareStatement(
            "DELETE FROM flights WHERE flight_id=? AND flight_id NOT IN (SELECT flight_id FROM bookings)"
        )) {
        p.setInt(1, Integer.parseInt(request.getParameter("delete")));
        p.executeUpdate();
    } catch(Exception e) {
        e.printStackTrace();
    }
    response.sendRedirect("flights.jsp");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Available Flights</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>

<%@ include file="../includes/admin_header.jspf" %>

<main class="container">
    <h1>Available Flights</h1>

    <div class="panel">
        <table>
            <tr>
                <th>Airline</th>
                <th>Flight</th>
                <th>Route</th>
                <th>Date</th>
                <th>Economy Price</th>
                <th>Action</th>
            </tr>

            <%
            try(Connection c = getConnection();
                Statement s = c.createStatement();
                ResultSet r = s.executeQuery("SELECT * FROM flights ORDER BY departure_date")) {

                while(r.next()) {
            %>

            <tr>
                <td><%=esc(r.getString("airline"))%></td>
                <td><%=esc(r.getString("flight_no"))%></td>
                <td>
                    <%=esc(r.getString("origin"))%> →
                    <%=esc(r.getString("destination"))%>
                </td>
                <td><%=esc(r.getString("departure_date"))%></td>
                <td>₹<%=r.getBigDecimal("economy_price")%></td>
                <td>
                    <a href="edit.jsp?id=<%=r.getInt("flight_id")%>">Edit</a>
                    |
                    <a href="flights.jsp?delete=<%=r.getInt("flight_id")%>"
                       onclick="return confirm('Delete this flight? Flights with bookings cannot be deleted.')">
                       Delete
                    </a>
                </td>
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