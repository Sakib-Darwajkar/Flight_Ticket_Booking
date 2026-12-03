
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<%
String message = "";
String messageType = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {

    String deleteId = request.getParameter("delete");

    if (deleteId != null && deleteId.matches("\\d+")) {

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(
                "DELETE FROM flights_new WHERE flight_id=?"
                + " AND NOT EXISTS (SELECT 1 FROM bookings b"
                + " WHERE b.flight_id=flights_new.flight_id)"
                + " AND NOT EXISTS (SELECT 1 FROM seats s"
                + " WHERE s.flight_id=flights_new.flight_id)"
            )
        ) {

            p.setInt(1, Integer.parseInt(deleteId));

            int rows = p.executeUpdate();

            if (rows > 0) {
                response.sendRedirect("flights.jsp?deleted=1");
                return;
            } else {
                response.sendRedirect("flights.jsp?error=linked");
                return;
            }

        } catch (Exception e) {

            application.log("Flight deletion error", e);

            response.sendRedirect("flights.jsp?error=failed");
            return;
        }
    }
}

if ("1".equals(request.getParameter("deleted"))) {
    message = "Flight deleted successfully!";
    messageType = "success";
}

if ("1".equals(request.getParameter("updated"))) {
    message = "Flight updated successfully!";
    messageType = "success";
}

if ("linked".equals(request.getParameter("error"))) {
    message = "Cannot delete this flight because it has existing bookings or seat records.";
    messageType = "error";
}

if ("failed".equals(request.getParameter("error"))) {
    message = "Unable to delete flight. Please check the database.";
    messageType = "error";
}
%>

<!DOCTYPE html>
<html>

<head>

    <title>Available Flights</title>

    <link rel="stylesheet" href="../css/style.css">

    <style>

        .flight-table-wrapper {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
        }

        .flight-table {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        .flight-table th {
            background: #123b66;
            color: white;
            padding: 14px;
            border: 1px solid #d1d5db;
            white-space: nowrap;
        }

        .flight-table td {
            padding: 13px;
            border: 1px solid #d1d5db;
            text-align: center;
        }

        .flight-table tr:hover {
            background: #f1f5f9;
        }

        .action-buttons {
            display: flex;
            justify-content: center;
            gap: 9px;
            align-items: center;
        }

        .edit-btn {
            display: inline-block;
            padding: 8px 17px;
            background: #e7f1ff;
            color: #0056b3;
            border: 1px solid #007bff;
            border-radius: 5px;
            text-decoration: none;
            font-weight: bold;
        }

        .edit-btn:hover {
            background: #007bff;
            color: white;
        }

        .delete-btn {
            padding: 8px 17px;
            background: #fff0f0;
            color: #dc3545;
            border: 1px solid #dc3545;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
        }

        .delete-btn:hover {
            background: #dc3545;
            color: white;
        }

        .success-message {
            padding: 13px;
            background: #d4edda;
            color: #155724;
            border: 1px solid #28a745;
            border-radius: 6px;
            margin-bottom: 18px;
        }

        .error-message {
            padding: 13px;
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #dc3545;
            border-radius: 6px;
            margin-bottom: 18px;
        }

        .empty-message {
            text-align: center;
            padding: 25px;
            color: #64748b;
        }

    </style>

</head>

<body>

<%@ include file="../includes/admin_header.jspf" %>

<main class="container">

    <h1>Available Flights</h1>

    <% if (!message.isEmpty()) { %>

        <div class="<%=messageType.equals("success")
            ? "success-message"
            : "error-message"%>">

            <%=esc(message)%>

        </div>

        <% if (messageType.equals("success")) { %>
            <script>
                alert("<%=message%>");
            </script>
        <% } %>

    <% } %>

    <div class="panel">

        <div class="flight-table-wrapper">

            <table class="flight-table">

                <thead>

                    <tr>
                        <th>Airline</th>
                        <th>Flight</th>
                        <th>Route</th>
                        <th>Date</th>
                        <th>Departure</th>
                        <th>Economy Price</th>
                        <th>Action</th>
                    </tr>

                </thead>

                <tbody>

                <%
                try (
                    Connection c = getConnection();
                    Statement s = c.createStatement();
                    ResultSet r = s.executeQuery(
                        "SELECT * FROM flights_new ORDER BY departure_date"
                    )
                ) {

                    int count = 0;

                    while (r.next()) {

                        count++;
                %>

                    <tr>

                        <td>
                            <%=esc(r.getString("airline"))%>
                        </td>

                        <td>
                            <%=esc(r.getString("flight_no"))%>
                        </td>

                        <td>
                            <%=esc(r.getString("origin"))%>
                            →
                            <%=esc(r.getString("destination"))%>
                        </td>

                        <td>
                            <%=esc(r.getString("departure_date"))%>
                        </td>

                        <td>
                            <%=esc(r.getString("departure_time"))%>
                        </td>

                        <td>
                            ₹<%=r.getBigDecimal("economy_price")%>
                        </td>

                        <td>

                            <div class="action-buttons">

                                <a
                                    href="edit.jsp?id=<%=r.getInt("flight_id")%>"
                                    class="edit-btn">
                                    Edit
                                </a>

                                <form
                                    method="post"
                                    action="flights.jsp"
                                    onsubmit="return confirm('Are you sure you want to delete this flight? This cannot be undone.');">

                                    <input
                                        type="hidden"
                                        name="delete"
                                        value="<%=r.getInt("flight_id")%>"
                                    >

                                    <button
                                        type="submit"
                                        class="delete-btn">
                                        Delete
                                    </button>

                                </form>

                            </div>

                        </td>

                    </tr>

                <%
                    }

                    if (count == 0) {
                %>

                    <tr>
                        <td colspan="7" class="empty-message">
                            No flights available.
                        </td>
                    </tr>

                <%
                    }

                } catch (Exception e) {

                    application.log("Flight listing error", e);
                %>

                    <tr>
                        <td colspan="7" class="empty-message">
                            Unable to retrieve flights.
                        </td>
                    </tr>

                <%
                }
                %>

                </tbody>

            </table>

        </div>

    </div>

</main>

</body>
</html>
