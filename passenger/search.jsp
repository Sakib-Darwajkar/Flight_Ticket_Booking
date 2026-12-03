
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/passenger_guard.jspf" %>

<%
String from = request.getParameter("from");
String to = request.getParameter("to");
String date = request.getParameter("date");
%>

<!DOCTYPE html>
<html>
<head>

<title>Search Flights</title>

<link rel="stylesheet" href="../css/style.css">

<style>

.flight {
    display: grid;
    grid-template-columns: 220px 1fr 180px;
    gap: 22px;
    align-items: center;
    padding: 20px;
    margin-bottom: 20px;
    border: 1px solid #dce3ec;
    border-radius: 12px;
    background: #ffffff;
    box-shadow: 0 3px 12px rgba(0,0,0,0.06);
}

.flight-image {
    width: 100%;
    height: 145px;
    overflow: hidden;
    border-radius: 9px;
    background: #edf2f7;
}

.plane-photo {
    width: 100%;
    height: 100%;
    object-fit: cover;
    display: block;
}

.flight-info h3 {
    margin: 8px 0;
    color: #123b66;
}

.flight-info p {
    margin: 7px 0;
}

.flight-airline {
    color: #123b66;
    font-size: 18px;
    font-weight: bold;
}

.flight-price {
    text-align: center;
}

.price {
    font-size: 23px;
    font-weight: bold;
    color: #123b66;
    margin-bottom: 15px;
}

.flight-price button {
    background: #007bff;
    color: white;
    border: none;
    padding: 11px 20px;
    border-radius: 6px;
    cursor: pointer;
    font-weight: bold;
}

.flight-price button:hover {
    background: #0056b3;
}

@media(max-width: 768px) {

    .flight {
        grid-template-columns: 1fr;
    }

    .flight-image {
        height: 190px;
    }

    .flight-price {
        text-align: left;
    }

}

</style>

</head>

<body>

<%@ include file="../includes/header.jspf" %>

<main class="container">

<h1>Find Your Flight</h1>

<div class="panel">

<form method="get" class="form-grid">

    <div>
        <label>From</label>
        <input name="from" required value="<%=esc(from)%>">
    </div>

    <div>
        <label>To</label>
        <input name="to" required value="<%=esc(to)%>">
    </div>

    <div>
        <label>Departure Date</label>
        <input type="date" name="date" required value="<%=esc(date)%>">
    </div>

    <div>
        <button type="submit">Search Flights</button>
    </div>

</form>

</div>

<%
if (from != null && to != null && date != null
        && !from.trim().isEmpty()
        && !to.trim().isEmpty()
        && !date.trim().isEmpty()) {

    String sql = "SELECT * FROM flights_new "
        + "WHERE LOWER(origin)=LOWER(?) "
        + "AND LOWER(destination)=LOWER(?) "
        + "AND departure_date=? "
        + "AND (economy_total + second_total + business_total + first_total - booked_count) > 0 "
        + "ORDER BY departure_time";

    try (Connection c = getConnection();
         PreparedStatement p = c.prepareStatement(sql)) {

        p.setString(1, from.trim());
        p.setString(2, to.trim());
        p.setString(3, date);

        try (ResultSet r = p.executeQuery()) {

            int count = 0;

            while (r.next()) {

                count++;

                String planeImage = r.getString("plane_image");

                String imagePath = null;

                if (planeImage != null && !planeImage.trim().isEmpty()) {
                    imagePath = request.getContextPath() + "/"
                        + planeImage.replace("\\", "/");
                }
%>

<div class="card flight">

    <!-- Aircraft Image -->

    <div class="flight-image">

        <% if (imagePath != null) { %>

            <img
                src="<%=esc(imagePath)%>"
                alt="<%=esc(r.getString("airline"))%> Aircraft"
                class="plane-photo"
                onerror="this.style.display='none';"
            >

        <% } else { %>

            <div style="width:100%;height:100%;
                        display:flex;align-items:center;
                        justify-content:center;color:#64748b;">
                Plane image unavailable
            </div>

        <% } %>

    </div>

    <!-- Airline Details -->

    <div class="flight-info">

        <div class="flight-airline">
            <%=esc(r.getString("airline"))%>
        </div>

        <p class="muted">
            Flight No: <%=esc(r.getString("flight_no"))%>
        </p>

        <h3>
            <%=esc(r.getString("origin"))%>
            →
            <%=esc(r.getString("destination"))%>
        </h3>

        <p>
            Departure:
            <%=esc(r.getString("departure_time"))%>
        </p>

        <p>
            Arrival:
            <%=esc(r.getString("arrival_time"))%>
        </p>

        <p class="muted">
            Date:
            <%=esc(r.getString("departure_date"))%>
        </p>

    </div>

    <!-- Price and Select Flight -->

    <div class="flight-price">

        <div class="price">
            ₹<%=r.getBigDecimal("economy_price")%>+
        </div>

        <form action="seats.jsp" method="get">

            <input
                type="hidden"
                name="flightId"
                value="<%=r.getInt("flight_id")%>"
            >

            <button type="submit">
                Select Flight
            </button>

        </form>

    </div>

</div>

<%
            }

            if (count == 0) {
%>

<p class="error">No matching flights found.</p>

<%
            }
        }

    } catch (Exception e) {

        application.log("Flight search error", e);
%>

<p class="error">
    Could not retrieve flights. Check database setup.
</p>

<%
    }
}
%>

</main>

</body>
</html>
