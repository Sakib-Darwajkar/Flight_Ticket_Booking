
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/passenger_guard.jspf" %>

<%
String pnr = request.getParameter("pnr");
int ticketCount = 0;
%>

<!DOCTYPE html>
<html>
<head>
<title>SKYWAY - Boarding Pass</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, Helvetica, sans-serif;
    background: #f2f5fa;
    color: #071b35;
}

/* NAVIGATION HEADER */

.topbar {
    width: 100%;
    min-height: 75px;
    background: #071b35;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 6%;
}

.topbar .brand {
    color: white;
    text-decoration: none;
    font-size: 27px;
    font-weight: 800;
}

.topbar .brand span {
    color: #28c7e8;
}

.topbar nav {
    display: flex;
    align-items: center;
    gap: 30px;
}

.topbar nav a {
    color: white;
    text-decoration: none;
    font-size: 15px;
    font-weight: 700;
}

.topbar nav a:hover {
    color: #28c7e8;
}

/* MAIN CONTAINER */

.container {
    max-width: 1300px;
    margin: 25px auto;
    padding: 0 25px;
}

/* PAGE HEADING */

.ticket-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
}

.ticket-heading h1 {
    font-size: 27px;
    font-weight: 800;
    margin-bottom: 5px;
}

.ticket-heading p {
    color: #64748b;
    font-size: 14px;
    font-weight: 600;
}

.print-btn {
    background: #0792ce;
    color: white;
    border: none;
    padding: 12px 23px;
    border-radius: 6px;
    font-size: 14px;
    font-weight: 800;
    cursor: pointer;
}

.print-btn:hover {
    background: #071b35;
}

/* BOARDING PASS */

.boarding-pass {
    background: white;
    border-radius: 12px;
    overflow: hidden;
    margin-bottom: 18px;
    border: 1px solid #dce5ef;
    box-shadow: 0 5px 18px rgba(7,27,53,0.09);
}

/* TICKET HEADER */

.ticket-header {
    background: #0792ce;
    color: white;
    min-height: 58px;
    padding: 7px 22px;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.brand-section {
    display: flex;
    align-items: center;
    gap: 12px;
}

.brand-plane {
    font-size: 32px;
}

.brand-name h2 {
    font-size: 26px;
    font-weight: 900;
    letter-spacing: 1px;
}

.brand-name h2 span {
    color: #28c7e8;
}

.brand-name small {
    font-size: 10px;
    font-weight: 800;
    letter-spacing: 4px;
}

.header-title {
    text-align: right;
    border-left: 1px solid rgba(255,255,255,0.5);
    padding-left: 23px;
}

.header-title h3 {
    font-size: 17px;
    font-weight: 900;
    letter-spacing: 1px;
}

.header-title small {
    display: block;
    font-size: 10px;
    font-weight: 700;
    margin-top: 3px;
}

/* TICKET BODY */

.ticket-content {
    display: grid;
    grid-template-columns: minmax(0,1fr) 220px;
}

/* MAIN DETAILS */

.ticket-details {
    padding: 13px 23px;
    min-width: 0;
}

/* FLIGHT ROUTE */

.flight-route {
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    gap: 12px;
    padding-bottom: 11px;
    margin-bottom: 12px;
    border-bottom: 1px solid #e2e8f0;
}

.route-location small {
    display: block;
    font-size: 11px;
    font-weight: 800;
    color: #64748b;
    margin-bottom: 3px;
    letter-spacing: 1px;
}

.route-location h1 {
    font-size: 30px;
    font-weight: 900;
    color: #071b35;
    overflow-wrap: anywhere;
}

.destination {
    text-align: right;
}

.route-icon {
    color: #0792ce;
    font-size: 21px;
    font-weight: 900;
    white-space: nowrap;
}

/* FLIGHT INFORMATION */

.ticket-info-grid {
    display: grid;
    grid-template-columns: repeat(3,minmax(0,1fr));
    gap: 13px 12px;
}

.info-item {
    min-width: 0;
}

.info-item small {
    display: block;
    color: #52677f;
    font-size: 10px;
    font-weight: 800;
    margin-bottom: 4px;
    letter-spacing: 0.4px;
}

.info-item strong {
    display: block;
    font-size: 15px;
    font-weight: 800;
    color: #071b35;
    overflow-wrap: anywhere;
}

/* RIGHT TICKET STUB */

.ticket-stub {
    background: #f1f7fb;
    border-left: 2px dashed #94a3b8;
    padding: 12px 14px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}

.stub-brand {
    font-size: 22px;
    font-weight: 900;
    color: #071b35;
    margin-bottom: 8px;
}

.stub-brand span {
    color: #0792ce;
}

/* STUB INFORMATION GRID */

.stub-info-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 8px 8px;
}

.stub-info {
    min-width: 0;
}

.stub-info small {
    display: block;
    color: #52677f;
    font-size: 9px;
    font-weight: 800;
    margin-bottom: 3px;
}

.stub-info strong {
    display: block;
    color: #071b35;
    font-size: 13px;
    font-weight: 900;
    overflow-wrap: anywhere;
}

.stub-info .stub-seat {
    font-size: 19px;
    color: #0792ce;
}

/* QR CODE */

.qr-container {
    width: 140px;
    height: 140px;
    margin: 9px auto 3px;
    background: white;
    border: 1px solid #dce5ef;
    padding: 5px;
    border-radius: 6px;
    display: flex;
    align-items: center;
    justify-content: center;
}

.qr-container img,
.qr-container canvas {
    width: 128px !important;
    height: 128px !important;
    display: block;
}

.scan-label {
    text-align: center;
    color: #0792ce;
    font-size: 10px;
    font-weight: 900;
    letter-spacing: 0.6px;
}

/* TICKET FOOTER */

.ticket-footer {
    background: #071b35;
    color: white;
    padding: 9px 18px;
    min-height: 35px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 10px;
    font-size: 10px;
    font-weight: 900;
    letter-spacing: 0.5px;
}

/* BACK LINK */

.back-link {
    display: inline-block;
    margin: 5px 0 25px;
    color: #0792ce;
    text-decoration: none;
    font-size: 14px;
    font-weight: 800;
}

.back-link:hover {
    color: #071b35;
}

.ticket-message {
    background: white;
    padding: 20px;
    border-radius: 8px;
    color: #dc2626;
    font-weight: 700;
}

/* RESPONSIVE DESIGN */

@media(max-width:800px) {

    .topbar {
        padding: 15px;
        flex-direction: column;
        gap: 15px;
    }

    .topbar nav {
        gap: 15px;
        flex-wrap: wrap;
        justify-content: center;
    }

    .ticket-heading {
        flex-direction: column;
        align-items: flex-start;
        gap: 12px;
    }

    .ticket-content {
        grid-template-columns: 1fr;
    }

    .ticket-stub {
        border-left: none;
        border-top: 2px dashed #94a3b8;
        padding: 15px;
        align-items: center;
    }

    .stub-info-grid {
        width: 100%;
        max-width: 300px;
    }

    .ticket-info-grid {
        grid-template-columns: repeat(2,minmax(0,1fr));
    }

    .ticket-footer {
        flex-wrap: wrap;
        justify-content: center;
        text-align: center;
    }
}

@media(max-width:450px) {

    .container {
        padding: 0 12px;
    }

    .ticket-header {
        padding: 9px 12px;
    }

    .brand-name h2 {
        font-size: 21px;
    }

    .header-title {
        padding-left: 10px;
    }

    .header-title h3 {
        font-size: 12px;
    }

    .route-location h1 {
        font-size: 21px;
    }

    .route-icon {
        font-size: 13px;
    }

    .ticket-info-grid {
        gap: 13px 8px;
    }

    .info-item strong {
        font-size: 13px;
    }

}

/* PRINT SETTINGS */

@media print {

    @page {
        size: A4 landscape;
        margin: 10mm;
    }

    body {
        background: white !important;
    }

    .topbar,
    .ticket-heading,
    .back-link {
        display: none !important;
    }

    .container {
        max-width: 100%;
        margin: 0;
        padding: 0;
    }

    .boarding-pass {
        box-shadow: none;
        border: 1px solid #94a3b8;
        break-inside: avoid;
        page-break-inside: avoid;
        margin-bottom: 10px;
    }

    .ticket-header {
        background: #0792ce !important;
        color: white !important;
        -webkit-print-color-adjust: exact;
        print-color-adjust: exact;
    }

    .ticket-footer {
        background: #071b35 !important;
        color: white !important;
        -webkit-print-color-adjust: exact;
        print-color-adjust: exact;
    }

    .ticket-stub {
        background: #f1f7fb !important;
        -webkit-print-color-adjust: exact;
        print-color-adjust: exact;
    }

    .ticket-content {
        grid-template-columns: minmax(0,1fr) 220px;
    }

}

</style>
</head>

<body>

<%@ include file="../includes/header.jspf" %>

<main class="container">

    <div class="ticket-heading">

        <div>
            <h1>Your Flight Tickets</h1>
            <p>Thank you for choosing SKYWAY Airways.</p>
        </div>

        <button class="print-btn" onclick="window.print()">
            Print Tickets
        </button>

    </div>

<%
if (pnr == null || pnr.trim().isEmpty()) {
%>

    <div class="ticket-message">
        Invalid booking reference.
    </div>

<%
} else {

try (Connection c = getConnection();

     PreparedStatement p = c.prepareStatement(
     "SELECT bp.*,b.pnr,b.travel_class,b.booking_date," +
     "b.payment_status,f.airline,f.flight_no,f.origin," +
     "f.destination,f.departure_date,f.departure_time," +
     "f.arrival_time FROM booking_passengers bp " +
     "JOIN bookings b ON bp.booking_id=b.booking_id " +
     "JOIN flights f ON b.flight_id=f.flight_id " +
     "WHERE b.pnr=? AND b.passenger_id=?")) {

    p.setString(1,pnr);
    p.setInt(2,(Integer)session.getAttribute("passengerId"));

    try (ResultSet r = p.executeQuery()) {

        while (r.next()) {

            ticketCount++;

            String ticketNo = r.getString("ticket_no");

            String verifyUrl = request.getScheme() + "://" +
                request.getServerName() +
                ((request.getServerPort()==80 ||
                  request.getServerPort()==443) ? "" :
                  ":" + request.getServerPort()) +
                request.getContextPath() +
                "/passenger/verify-ticket.jsp?pnr=" +
                URLEncoder.encode(r.getString("pnr"),"UTF-8") +
                "&ticket=" +
                URLEncoder.encode(ticketNo,"UTF-8");

%>

    <section class="boarding-pass">

        <!-- TICKET HEADER -->

        <div class="ticket-header">

            <div class="brand-section">

                <div class="brand-plane">✈</div>

                <div class="brand-name">
                    <h2>SKY<span>WAY</span></h2>
                    <small>AIRWAYS</small>
                </div>

            </div>

            <div class="header-title">
                <h3>BOARDING PASS</h3>
                <small>PASSENGER COPY</small>
            </div>

        </div>

        <!-- TICKET BODY -->

        <div class="ticket-content">

            <div class="ticket-details">

                <!-- ROUTE -->

                <div class="flight-route">

                    <div class="route-location">
                        <small>FROM</small>
                        <h1><%=esc(r.getString("origin"))%></h1>
                    </div>

                    <div class="route-icon">
                        ✈ ───── →
                    </div>

                    <div class="route-location destination">
                        <small>TO</small>
                        <h1><%=esc(r.getString("destination"))%></h1>
                    </div>

                </div>

                <!-- FLIGHT INFORMATION -->

                <div class="ticket-info-grid">

                    <div class="info-item">
                        <small>NAME OF PASSENGER</small>
                        <strong><%=esc(r.getString("full_name"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>AIRLINE</small>
                        <strong><%=esc(r.getString("airline"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>FLIGHT NO.</small>
                        <strong><%=esc(r.getString("flight_no"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>DEPARTURE DATE</small>
                        <strong><%=esc(r.getString("departure_date"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>DEPARTURE TIME</small>
                        <strong><%=esc(r.getString("departure_time"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>ARRIVAL TIME</small>
                        <strong><%=esc(r.getString("arrival_time"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>CLASS</small>
                        <strong><%=esc(r.getString("travel_class"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>PNR NUMBER</small>
                        <strong><%=esc(r.getString("pnr"))%></strong>
                    </div>

                    <div class="info-item">
                        <small>TICKET NUMBER</small>
                        <strong><%=esc(ticketNo)%></strong>
                    </div>

                </div>

            </div>

            <!-- RIGHT TICKET STUB -->

            <div class="ticket-stub">

                <div class="stub-brand">
                    SKY<span>WAY</span>
                </div>

                <div class="stub-info-grid">

                    <div class="stub-info">
                        <small>PASSENGER</small>
                        <strong><%=esc(r.getString("full_name"))%></strong>
                    </div>

                    <div class="stub-info">
                        <small>FLIGHT NO.</small>
                        <strong><%=esc(r.getString("flight_no"))%></strong>
                    </div>

                    <div class="stub-info">
                        <small>SEAT</small>
                        <strong class="stub-seat">
                            <%=esc(r.getString("seat_no"))%>
                        </strong>
                    </div>

                    <div class="stub-info">
                        <small>DATE</small>
                        <strong><%=esc(r.getString("departure_date"))%></strong>
                    </div>

                    <div class="stub-info">
                        <small>PNR</small>
                        <strong><%=esc(r.getString("pnr"))%></strong>
                    </div>

                    <div class="stub-info">
                        <small>CLASS</small>
                        <strong><%=esc(r.getString("travel_class"))%></strong>
                    </div>

                </div>

                <!-- QR CODE -->

                <div class="qr-container"
                     data-url="<%=esc(verifyUrl)%>">
                </div>

                <div class="scan-label">
                    SCAN TO VERIFY TICKET
                </div>

            </div>

        </div>

        <!-- TICKET FOOTER -->

        <div class="ticket-footer">

            <span>✈ SKYWAY AIRWAYS</span>

            <span>
                PAYMENT: <%=esc(r.getString("payment_status"))%>
            </span>

            <span>HAVE A SAFE JOURNEY!</span>

        </div>

    </section>

<%
        }

        if (ticketCount == 0) {
%>

    <div class="ticket-message">
        No tickets found for this booking reference.
    </div>

<%
        }
    }

} catch (Exception e) {

    application.log("Ticket generation error",e);
%>

    <div class="ticket-message">
        Unable to generate your tickets. Please try again.
    </div>

<%
}
}
%>

    <a href="bookings.jsp" class="back-link">
        ← Back to My Bookings
    </a>

</main>

<!-- QR CODE GENERATOR -->

<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>

<script>

document.querySelectorAll(".qr-container").forEach(function(element) {

    if (typeof QRCode !== "undefined") {

        new QRCode(element, {
            text: element.dataset.url,
            width: 128,
            height: 128,
            colorDark: "#071b35",
            colorLight: "#ffffff",
            correctLevel: QRCode.CorrectLevel.H
        });

    } else {

        element.innerHTML = "QR unavailable";

    }

});

</script>

</body>
</html>
