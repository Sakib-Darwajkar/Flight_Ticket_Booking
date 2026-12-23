
<%@ page import="java.sql.*" %>

<%@ include file="../includes/db.jspf" %>

<%
    String msg = request.getParameter("registered") != null
            ? "Registration successful. Please log in."
            : "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(
                "SELECT passenger_id, full_name FROM passengers " +
                "WHERE email=? AND password_hash=?"
            )
        ) {

            p.setString(1, request.getParameter("email"));
            p.setString(2, hashPassword(request.getParameter("password")));

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {

                    session.setAttribute("passengerId", r.getInt(1));
                    session.setAttribute("passengerName", r.getString(2));

                    response.sendRedirect("../passenger/home.jsp");
                    return;

                } else {

                    msg = "Invalid email or password.";

                }
            }

        } catch (Exception e) {

            msg = "Unable to connect to database. Check setup.";

        }
    }
%>

<!DOCTYPE html>
<html>

<head>
    <title>Passenger Login</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <div class="container">

        <div class="panel" style="max-width:480px; margin:60px auto">

            <h1>Welcome aboard</h1>

            <p class="muted">
                Sign in to manage your journeys.
            </p>

            <p class="error">
                <%= esc(msg) %>
            </p>

            <form method="post">

                <label>Email</label>
                <input type="email" name="email" required>

                <label>Password</label>
                <input type="password" name="password" required>

                <button>Login</button>

            </form>

            <p>
                New passenger?
                <a href="register.jsp">Create account</a>
            </p>

            <p>
                <a href="../admin/login.jsp">Admin login</a>
            </p>

        </div>

    </div>

</body>
</html>
