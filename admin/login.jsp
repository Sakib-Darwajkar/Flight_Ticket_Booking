
<%@ page import="java.sql.*" %>

<%@ include file="../includes/db.jspf" %>

<%
    String msg = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(
                "SELECT admin_id, username FROM admins " +
                "WHERE username=? AND password_hash=?"
            )
        ) {

            p.setString(1, request.getParameter("username"));
            p.setString(2, hashPassword(request.getParameter("password")));

            try (ResultSet r = p.executeQuery()) {

                if (r.next()) {

                    session.setAttribute("adminId", r.getInt(1));
                    session.setAttribute("adminName", r.getString(2));

                    response.sendRedirect("dashboard.jsp");
                    return;

                } else {

                    msg = "Invalid admin credentials.";

                }
            }

        } catch (Exception e) {

            msg = "Database connection failed.";

        }
    }
%>

<!DOCTYPE html>
<html>

<head>
    <title>Admin Login</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <div class="container">

        <div class="panel" style="max-width:460px; margin:60px auto">

            <h1>Admin sign in</h1>

            <p class="error"><%= esc(msg) %></p>

            <form method="post">

                <label>Username</label>
                <input name="username" required>

                <label>Password</label>
                <input type="password" name="password" required>

                <button>Login</button>

            </form>

            <a href="../auth/login.jsp">Passenger login</a>

        </div>

    </div>

</body>
</html>
