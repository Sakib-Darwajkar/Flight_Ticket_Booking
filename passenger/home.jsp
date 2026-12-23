
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ include file="../includes/passenger_guard.jspf" %>

<!DOCTYPE html>
<html>

<head>
    <title>Skyway | Home</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

    <%@ include file="../includes/header.jspf" %>

    <main class="container">

        <!-- Hero Section -->
        <section class="hero">

            <h1>Explore the world, one flight at a time.</h1>

            <p>
                Find great fares, choose your seat and keep every trip in one place.
            </p>

            <a class="btn" href="search.jsp">Search flights</a>

        </section>

        <!-- Popular Destinations -->
        <h2>Popular destinations</h2>

        <div class="grid">

            <div class="card">
                <h3>Dubai</h3>
                <p class="muted">Discover a city of icons.</p>
            </div>

            <div class="card">
                <h3>Singapore</h3>
                <p class="muted">A vibrant city escape.</p>
            </div>

            <div class="card">
                <h3>Delhi</h3>
                <p class="muted">History, culture and cuisine.</p>
            </div>

        </div>

    </main>

    <!-- Footer -->
    <div class="footer">
        © Skyway Flight Booking
    </div>

</body>
</html>
