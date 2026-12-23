
<%@ page import="java.sql.*" %>

<%@ include file="../includes/db.jspf" %>

<%
    String msg = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String pass = request.getParameter("password");

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(
                "INSERT INTO passengers(full_name, email, mobile, password_hash) " +
                "VALUES(?,?,?,?)"
            )
        ) {

            p.setString(1, name);
            p.setString(2, email);
            p.setString(3, phone);
            p.setString(4, hashPassword(pass));

            p.executeUpdate();

            response.sendRedirect("login.jsp?registered=1");
            return;

        } catch (Exception e) {

            msg = "Registration failed. Email may already be registered.";

        }
    }
%>

<!DOCTYPE html>
<html>

<head>
    <title>Passenger Registration</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <div class="container">

        <div class="panel" style="max-width:520px; margin:50px auto">

            <h1>Create passenger account</h1>

            <p class="error">
                <%= esc(msg) %>
            </p>

            <form method="post" onsubmit="return validateRequired(this)">

                <label>Full name</label>
                <input name="name" required>

                <label>Email</label>
                <input type="email" name="email" required>

                <label>Mobile</label>
                <input name="phone" required>

                <label>Password</label>
                <input type="password" name="password" minlength="6" required>

                <button>Create account</button>

            </form>

            <p>
                Already registered?
                <a href="login.jsp">Login</a>
            </p>

        </div>

    </div>

    <script src="../js/app.js"></script>

</body>
</html>
