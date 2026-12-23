
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*,java.math.*" %>

<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/passenger_guard.jspf" %>

<%
String[] seats = (String[]) session.getAttribute("selectedSeats");

if (seats == null) {
    response.sendRedirect("search.jsp");
    return;
}

if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("confirm") != null) {
    String[] names = (String[]) session.getAttribute("p_names");
    String[] ages = (String[]) session.getAttribute("p_ages");
    String[] genders = (String[]) session.getAttribute("p_genders");
    String[] emails = (String[]) session.getAttribute("p_emails");
    String[] mobiles = (String[]) session.getAttribute("p_mobiles");
}

if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("pname") != null) {
    session.setAttribute("p_names", request.getParameterValues("pname"));
    session.setAttribute("p_ages", request.getParameterValues("age"));
    session.setAttribute("p_genders", request.getParameterValues("gender"));
    session.setAttribute("p_emails", request.getParameterValues("email"));
    session.setAttribute("p_mobiles", request.getParameterValues("mobile"));
}

int fid = (Integer) session.getAttribute("flightId");
String cls = (String) session.getAttribute("travelClass");

BigDecimal price = BigDecimal.ZERO;
String airline = "";
String flightNo = "";

try (
    Connection c = getConnection();
    PreparedStatement p = c.prepareStatement(
        "SELECT airline,flight_no,economy_price,second_price,business_price,first_price FROM flights WHERE flight_id=?"
    )
) {
    p.setInt(1, fid);

    try (ResultSet r = p.executeQuery()) {
        if (r.next()) {
            airline = r.getString(1);
            flightNo = r.getString(2);

            price = r.getBigDecimal(
                cls.equals("Business") ? "business_price" :
                cls.equals("First") ? "first_price" :
                cls.equals("Second") ? "second_price" :
                "economy_price"
            );
        }
    }
}

BigDecimal total = price.multiply(new BigDecimal(seats.length));

if (
    "POST".equalsIgnoreCase(request.getMethod()) &&
    "yes".equals(request.getParameter("confirm"))
) {
    String[] names = (String[]) session.getAttribute("p_names");
    String[] ages = (String[]) session.getAttribute("p_ages");
    String[] genders = (String[]) session.getAttribute("p_genders");
    String[] emails = (String[]) session.getAttribute("p_emails");
    String[] mobiles = (String[]) session.getAttribute("p_mobiles");

    if (names == null || names.length != seats.length) {
        response.sendRedirect("passenger-details.jsp");
        return;
    }

    Connection c = null;

    try {
        c = getConnection();
        c.setAutoCommit(false);

        String pnr = "SW" + makeCode(6);

        try (
            PreparedStatement chk = c.prepareStatement(
                "SELECT COUNT(*) FROM seats WHERE flight_id=? AND travel_class=? AND seat_no=? AND status='BOOKED'"
            );

            PreparedStatement insSeat = c.prepareStatement(
                "INSERT INTO seats(flight_id,travel_class,seat_no,status,booking_pnr) VALUES(?,?,?,'BOOKED',?)"
            );

            PreparedStatement insBook = c.prepareStatement(
                "INSERT INTO bookings(passenger_id,flight_id,pnr,travel_class,total_amount,booking_status,payment_status) VALUES(?,?,?,?,?,'CONFIRMED','PAID')",
                Statement.RETURN_GENERATED_KEYS
            )
        ) {

            for (String s : seats) {
                chk.setInt(1, fid);
                chk.setString(2, cls);
                chk.setString(3, s);

                try (ResultSet rr = chk.executeQuery()) {
                    rr.next();

                    if (rr.getInt(1) > 0) {
                        throw new Exception("Seat " + s + " is no longer available.");
                    }
                }
            }

            insBook.setInt(1, (Integer) session.getAttribute("passengerId"));
            insBook.setInt(2, fid);
            insBook.setString(3, pnr);
            insBook.setString(4, cls);
            insBook.setBigDecimal(5, total);
            insBook.executeUpdate();

            int bid;

            try (ResultSet k = insBook.getGeneratedKeys()) {
                k.next();
                bid = k.getInt(1);
            }

            try (
                PreparedStatement ip = c.prepareStatement(
                    "INSERT INTO booking_passengers(booking_id,full_name,age,gender,email,mobile,seat_no,ticket_no) VALUES(?,?,?,?,?,?,?,?)"
                )
            ) {
                for (int i = 0; i < seats.length; i++) {
                    insSeat.setInt(1, fid);
                    insSeat.setString(2, cls);
                    insSeat.setString(3, seats[i]);
                    insSeat.setString(4, pnr);
                    insSeat.executeUpdate();

                    ip.setInt(1, bid);
                    ip.setString(2, names[i]);
                    ip.setInt(3, Integer.parseInt(ages[i]));
                    ip.setString(4, genders[i]);
                    ip.setString(5, emails[i]);
                    ip.setString(6, mobiles[i]);
                    ip.setString(7, seats[i]);
                    ip.setString(8, "TK" + makeCode(10));
                    ip.executeUpdate();
                }
            }

            try (
                PreparedStatement pay = c.prepareStatement(
                    "INSERT INTO payments(booking_id,amount,method,payment_status) VALUES(?,?,?,'SUCCESS')"
                )
            ) {
                pay.setInt(1, bid);
                pay.setBigDecimal(2, total);
                pay.setString(3, request.getParameter("method"));
                pay.executeUpdate();
            }
        }

        c.commit();

        session.setAttribute("lastPNR", pnr);
        session.removeAttribute("selectedSeats");

        response.sendRedirect("ticket.jsp?pnr=" + pnr);
        return;

    } catch (Exception e) {
        if (c != null) {
            c.rollback();
        }

        request.setAttribute("payError", e.getMessage());

    } finally {
        if (c != null) {
            c.close();
        }
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Demo Payment</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <%@ include file="../includes/header.jspf" %>

    <main class="container">

        <h1>Payment confirmation</h1>

        <div class="panel">

            <p>
                <b>DEMO PAYMENT ONLY — no real money will be charged.</b>
            </p>

            <p>
                <%= esc(airline) %> ·
                <%= esc(flightNo) %> ·
                <%= esc(cls) %>
            </p>

            <p>
                Seats: <%= String.join(", ", seats) %>
            </p>

            <p>
                Passengers: <%= seats.length %>
            </p>

            <h2>
                Total: ₹<%= total %>
            </h2>

            <p class="error">
                <%= esc(request.getAttribute("payError")) %>
            </p>

            <form method="post">

                <label>Payment method</label>

                <select name="method">
                    <option>UPI Demo</option>
                    <option>Card Demo</option>
                    <option>Net Banking Demo</option>
                </select>

                <input type="hidden" name="confirm" value="yes">

                <button>Confirm demo payment</button>

            </form>

        </div>

    </main>

</body>
</html>
