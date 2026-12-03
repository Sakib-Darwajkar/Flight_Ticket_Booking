
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/passenger_guard.jspf" %>

<%
String flightIdParam = request.getParameter("flightId");

if (flightIdParam == null || !flightIdParam.matches("\\d+")) {
    response.sendRedirect("home.jsp");
    return;
}

int fid = Integer.parseInt(flightIdParam);

String cls = request.getParameter("class");

if (cls == null || cls.trim().isEmpty()) {
    cls = "Economy";
}

if (!Arrays.asList("Economy", "Second", "Business", "First").contains(cls)) {
    cls = "Economy";
}

String[] selected = request.getParameterValues("seats");

if ("POST".equalsIgnoreCase(request.getMethod())
        && selected != null && selected.length > 0) {

    session.setAttribute("flightId", fid);
    session.setAttribute("travelClass", cls);
    session.setAttribute("selectedSeats", selected);

    response.sendRedirect("passenger-details.jsp");
    return;
}

String airline = "";
String origin = "";
String dest = "";
String flightNo = "";

BigDecimal price = BigDecimal.ZERO;

int total = 0;
boolean flightFound = false;

String priceColumn = cls.equals("Business") ? "business_price"
    : cls.equals("First") ? "first_price"
    : cls.equals("Second") ? "second_price"
    : "economy_price";

String totalColumn = cls.equals("Business") ? "business_total"
    : cls.equals("First") ? "first_total"
    : cls.equals("Second") ? "second_total"
    : "economy_total";

try (
    Connection c = getConnection();
    PreparedStatement p = c.prepareStatement(
        "SELECT airline, flight_no, origin, destination, "
        + priceColumn + ", " + totalColumn
        + " FROM flights_new WHERE flight_id=?"
    )
) {

    p.setInt(1, fid);

    try (ResultSet r = p.executeQuery()) {

        if (r.next()) {

            flightFound = true;

            airline = r.getString("airline");
            origin = r.getString("origin");
            dest = r.getString("destination");
            flightNo = r.getString("flight_no");

            price = r.getBigDecimal(priceColumn);
            total = r.getInt(totalColumn);
        }
    }
}

if (!flightFound) {
    response.sendRedirect("search.jsp");
    return;
}

// Get already booked seats

Set<String> booked = new HashSet<>();

try (
    Connection c = getConnection();
    PreparedStatement p = c.prepareStatement(
        "SELECT seat_no FROM seats "
        + "WHERE flight_id=? AND travel_class=? "
        + "AND status='BOOKED'"
    )
) {

    p.setInt(1, fid);
    p.setString(2, cls);

    try (ResultSet r = p.executeQuery()) {

        while (r.next()) {
            booked.add(r.getString("seat_no"));
        }
    }
}

// Calculate available seats

int available = Math.max(0, total - booked.size());

%>

<!DOCTYPE html>
<html>

<head>

    <title>Select Seats</title>

    <link rel="stylesheet" href="../css/style.css">

    <style>

        .seat-info {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
            margin: 20px 0;
        }

        .seat-grid {
            display: grid;
            grid-template-columns: repeat(6, 1fr);
            gap: 12px;
            max-width: 450px;
            margin: 25px 0;
        }

        .seat {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 45px;
            border: 1px solid #198754;
            border-radius: 7px;
            background: #e8f5ed;
            color: #155724;
            cursor: pointer;
            font-weight: bold;
        }

        .seat input {
            display: none;
        }

        .seat:has(input:checked) {
            background: #007bff;
            border-color: #007bff;
            color: white;
        }

        .seat.booked {
            background: #dc3545;
            border-color: #dc3545;
            color: white;
            cursor: not-allowed;
        }

        .seat-legend {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
            margin: 20px 0;
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 7px;
        }

        .legend-box {
            width: 18px;
            height: 18px;
            border-radius: 4px;
        }

        .available-box {
            background: #198754;
        }

        .selected-box {
            background: #007bff;
        }

        .booked-box {
            background: #dc3545;
        }

        .seat:has(input:focus-visible) {
            outline: 3px solid #80bdff;
            outline-offset: 2px;
        }

        @media(max-width: 500px) {
            .seat-grid {
                grid-template-columns: repeat(4, 1fr);
            }
        }

    </style>

</head>

<body>

<%@ include file="../includes/header.jspf" %>

<main class="container">

    <h1>Select your seats</h1>

    <div class="panel">

        <!-- Flight Details -->

        <p>
            <b><%=esc(airline)%> <%=esc(flightNo)%></b>
            ·
            <%=esc(origin)%> to <%=esc(dest)%>
        </p>

        <!-- Travel Class Selection -->

        <form method="get">

            <input
                type="hidden"
                name="flightId"
                value="<%=fid%>"
            >

            <label>Travel class</label>

            <select name="class" onchange="this.form.submit()">

                <option value="Economy"
                    <%=cls.equals("Economy") ? "selected" : ""%>>
                    Economy
                </option>

                <option value="Second"
                    <%=cls.equals("Second") ? "selected" : ""%>>
                    Second
                </option>

                <option value="Business"
                    <%=cls.equals("Business") ? "selected" : ""%>>
                    Business
                </option>

                <option value="First"
                    <%=cls.equals("First") ? "selected" : ""%>>
                    First
                </option>

            </select>

        </form>

        <div class="seat-info">

            <p>
                Price per seat:
                <b>₹<%=price%></b>
            </p>

            <p>
                Total seats:
                <b><%=total%></b>
            </p>

            <p>
                Available seats:
                <b><%=available%></b>
            </p>

        </div>

        <!-- Seat Legend -->

        <div class="seat-legend">

            <div class="legend-item">
                <span class="legend-box available-box"></span>
                Available
            </div>

            <div class="legend-item">
                <span class="legend-box selected-box"></span>
                Selected
            </div>

            <div class="legend-item">
                <span class="legend-box booked-box"></span>
                Booked
            </div>

        </div>

        <!-- Seat Selection -->

        <form method="post">

            <input
                type="hidden"
                name="flightId"
                value="<%=fid%>"
            >

            <input
                type="hidden"
                name="class"
                value="<%=esc(cls)%>"
            >

            <div class="seat-grid">

                <%
                for (int i = 1; i <= Math.min(total, 60); i++) {

                    String sn = cls.substring(0, 1).toUpperCase()
                        + String.format("%02d", i);

                    boolean b = booked.contains(sn);
                %>

                    <label class="seat <%=b ? "booked" : ""%>">

                        <% if (!b) { %>

                            <input
                                type="checkbox"
                                name="seats"
                                value="<%=sn%>"
                            >

                        <% } %>

                        <%=sn%>

                    </label>

                <%
                }
                %>

            </div>

            <!-- Selected Seat Count -->

            <p>
                Selected seats:
                <b id="seatCount">0</b>
            </p>

            <button
                type="submit"
                <%=available == 0 ? "disabled" : ""%>
            >
                Continue
            </button>

        </form>

    </div>

</main>

<script>

const seatCheckboxes = document.querySelectorAll(
    'input[name="seats"]'
);

const seatCount = document.getElementById("seatCount");

function updateSeatCount() {

    let count = 0;

    seatCheckboxes.forEach(function(seat) {

        if (seat.checked) {
            count++;
        }

    });

    seatCount.textContent = count;
}

seatCheckboxes.forEach(function(seat) {

    seat.addEventListener("change", updateSeatCount);

});

</script>

<script src="../js/app.js"></script>

</body>
</html>
