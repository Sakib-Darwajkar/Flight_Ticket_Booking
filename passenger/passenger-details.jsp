
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ include file="../includes/passenger_guard.jspf" %>

<%
    String[] seats = (String[]) session.getAttribute("selectedSeats");

    if (seats == null || seats.length == 0) {
        response.sendRedirect("search.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>

<head>
    <title>Passenger Details</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <%@ include file="../includes/header.jspf" %>

    <main class="container">

        <h1>Passenger details</h1>

        <form action="payment.jsp" method="post"
              onsubmit="return validateRequired(this)">

            <%
                for (int i = 0; i < seats.length; i++) {
            %>

            <div class="panel">

                <h3>
                    Passenger <%= i + 1 %> · Seat <%= seats[i] %>
                </h3>

                <input type="hidden" name="seat" value="<%= seats[i] %>">

                <label>Full name</label>
                <input name="pname" required>

                <label>Age</label>
                <input type="number" name="age" min="1" max="120" required>

                <label>Gender</label>

                <select name="gender" required>
                    <option value="">Select</option>
                    <option>Male</option>
                    <option>Female</option>
                    <option>Other</option>
                </select>

                <label>Email</label>
                <input type="email" name="email" required>

                <label>Mobile</label>
                <input name="mobile" required>

            </div>

            <%
                }
            %>

            <button>Continue to payment</button>

        </form>

    </main>

    <script src="../js/app.js"></script>

</body>
</html>
