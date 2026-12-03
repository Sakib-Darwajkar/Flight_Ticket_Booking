
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.io.*" %>
<%@ page import="java.nio.file.*" %>
<%@ page import="java.util.UUID" %>
<%@ page import="java.util.Locale" %>
<%@ page import="jakarta.servlet.http.Part" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<%!
    String partValue(Part part) throws IOException {
        if (part == null) return "";

        try (InputStream in = part.getInputStream()) {
            return new String(in.readAllBytes(), "UTF-8").trim();
        }
    }

    String timeValue(String value) {
        if (value == null) return "";
        return value.length() >= 5 ? value.substring(0, 5) : value;
    }
%>

<%
request.setCharacterEncoding("UTF-8");

String idParam = request.getParameter("id");

if (idParam == null || !idParam.matches("\\d+")) {
    response.sendRedirect("flights.jsp");
    return;
}

int id = Integer.parseInt(idParam);

String airline = "";
String flightNo = "";
String origin = "";
String destination = "";
String departureDate = "";
String departureTime = "";
String arrivalDate = "";
String arrivalTime = "";

String economyPrice = "";
String secondPrice = "";
String businessPrice = "";
String firstPrice = "";

String planeImage = "";

int economyTotal = 0;
int secondTotal = 0;
int businessTotal = 0;
int firstTotal = 0;
int bookedCount = 0;

String message = "";

// Load flight details

try (
    Connection c = getConnection();
    PreparedStatement p = c.prepareStatement(
        "SELECT * FROM flights_new WHERE flight_id=?"
    )
) {

    p.setInt(1, id);

    try (ResultSet r = p.executeQuery()) {

        if (!r.next()) {
            response.sendRedirect("flights.jsp");
            return;
        }

        airline = r.getString("airline");
        flightNo = r.getString("flight_no");
        origin = r.getString("origin");
        destination = r.getString("destination");

        departureDate = r.getString("departure_date");
        departureTime = timeValue(r.getString("departure_time"));

        arrivalDate = r.getString("arrival_date");
        arrivalTime = timeValue(r.getString("arrival_time"));

        economyPrice = r.getString("economy_price");
        secondPrice = r.getString("second_price");
        businessPrice = r.getString("business_price");
        firstPrice = r.getString("first_price");

        economyTotal = r.getInt("economy_total");
        secondTotal = r.getInt("second_total");
        businessTotal = r.getInt("business_total");
        firstTotal = r.getInt("first_total");

        bookedCount = r.getInt("booked_count");

        planeImage = r.getString("plane_image");
        if (planeImage == null) planeImage = "";
    }

} catch (Exception e) {
    application.log("Flight loading error", e);
    message = "Unable to load flight details: " + e.getMessage();
}

// Update flight

if ("POST".equalsIgnoreCase(request.getMethod())) {

    Path savedImage = null;

    try {

        String action = partValue(request.getPart("action"));

        if (!"update".equals(action)) {
            throw new Exception("Invalid update request.");
        }

        airline = partValue(request.getPart("airline"));
        flightNo = partValue(request.getPart("flight_no"));
        origin = partValue(request.getPart("origin"));
        destination = partValue(request.getPart("destination"));

        departureDate = partValue(request.getPart("departure_date"));
        departureTime = partValue(request.getPart("departure_time"));

        arrivalDate = partValue(request.getPart("arrival_date"));
        arrivalTime = partValue(request.getPart("arrival_time"));

        economyPrice = partValue(request.getPart("economy_price"));
        secondPrice = partValue(request.getPart("second_price"));
        businessPrice = partValue(request.getPart("business_price"));
        firstPrice = partValue(request.getPart("first_price"));

        economyTotal = Integer.parseInt(
            partValue(request.getPart("economy_total"))
        );

        secondTotal = Integer.parseInt(
            partValue(request.getPart("second_total"))
        );

        businessTotal = Integer.parseInt(
            partValue(request.getPart("business_total"))
        );

        firstTotal = Integer.parseInt(
            partValue(request.getPart("first_total"))
        );

        if (
            airline.isEmpty() ||
            flightNo.isEmpty() ||
            origin.isEmpty() ||
            destination.isEmpty() ||
            departureDate.isEmpty() ||
            departureTime.isEmpty() ||
            arrivalDate.isEmpty() ||
            arrivalTime.isEmpty()
        ) {
            throw new Exception("Please fill in all required fields.");
        }

        if (
            economyTotal < 0 ||
            secondTotal < 0 ||
            businessTotal < 0 ||
            firstTotal < 0
        ) {
            throw new Exception("Seat quantities cannot be negative.");
        }

        java.math.BigDecimal eco =
            new java.math.BigDecimal(economyPrice);

        java.math.BigDecimal second =
            new java.math.BigDecimal(secondPrice);

        java.math.BigDecimal business =
            new java.math.BigDecimal(businessPrice);

        java.math.BigDecimal first =
            new java.math.BigDecimal(firstPrice);

        if (
            eco.signum() < 0 ||
            second.signum() < 0 ||
            business.signum() < 0 ||
            first.signum() < 0
        ) {
            throw new Exception("Prices cannot be negative.");
        }

        java.sql.Date depDate =
            java.sql.Date.valueOf(departureDate);

        java.sql.Date arrDate =
            java.sql.Date.valueOf(arrivalDate);

        java.sql.Time depTime =
            java.sql.Time.valueOf(
                departureTime.length() == 5
                    ? departureTime + ":00"
                    : departureTime
            );

        java.sql.Time arrTime =
            java.sql.Time.valueOf(
                arrivalTime.length() == 5
                    ? arrivalTime + ":00"
                    : arrivalTime
            );

        if (arrDate.before(depDate)) {
            throw new Exception(
                "Arrival date cannot be before departure date."
            );
        }

        // Check existing booked capacity

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(
                "SELECT booked_count FROM flights_new WHERE flight_id=?"
            )
        ) {

            p.setInt(1, id);

            try (ResultSet r = p.executeQuery()) {

                if (!r.next()) {
                    throw new Exception("Flight not found.");
                }

                bookedCount = r.getInt("booked_count");
            }
        }

        int totalSeats = economyTotal + secondTotal
            + businessTotal + firstTotal;

        if (totalSeats < bookedCount) {
            throw new Exception(
                "Total seat capacity cannot be less than booked seats ("
                + bookedCount + ")."
            );
        }

        // Handle new plane image

        String newImage = planeImage;

        Part imagePart = request.getPart("plane_image");

        if (imagePart != null && imagePart.getSize() > 0) {

            if (imagePart.getSize() > 5242880) {
                throw new Exception("Image size cannot exceed 5 MB.");
            }

            String originalName = imagePart.getSubmittedFileName();

            if (originalName == null || !originalName.contains(".")) {
                throw new Exception("Invalid image file.");
            }

            String extension = originalName.substring(
                originalName.lastIndexOf(".") + 1
            ).toLowerCase(Locale.ROOT);

            if (!extension.matches("jpg|jpeg|png|webp")) {
                throw new Exception(
                    "Only JPG, JPEG, PNG and WEBP images are allowed."
                );
            }

            String contentType = imagePart.getContentType();

            if (
                contentType == null ||
                !(
                    contentType.equalsIgnoreCase("image/jpeg") ||
                    contentType.equalsIgnoreCase("image/png") ||
                    contentType.equalsIgnoreCase("image/webp")
                )
            ) {
                throw new Exception("Invalid image type.");
            }

            String folderPath =
                application.getRealPath("/images/plane");

            if (folderPath == null) {
                throw new Exception("Image folder not found.");
            }

            File folder = new File(folderPath);

            if (!folder.exists() && !folder.mkdirs()) {
                throw new Exception("Unable to create image folder.");
            }

            String fileName =
                UUID.randomUUID().toString() + "." + extension;

            savedImage = new File(folder, fileName).toPath();

            try (InputStream in = imagePart.getInputStream()) {
                Files.copy(in, savedImage);
            }

            newImage = "images/plane/" + fileName;
        }

        // Update flights_new

        String sql =
            "UPDATE flights_new SET "
            + "airline=?, flight_no=?, origin=?, destination=?, "
            + "departure_date=?, departure_time=?, "
            + "arrival_date=?, arrival_time=?, "
            + "economy_total=?, second_total=?, "
            + "business_total=?, first_total=?, "
            + "economy_price=?, second_price=?, "
            + "business_price=?, first_price=?, "
            + "plane_image=? "
            + "WHERE flight_id=?";

        try (
            Connection c = getConnection();
            PreparedStatement p = c.prepareStatement(sql)
        ) {

            p.setString(1, airline);
            p.setString(2, flightNo);
            p.setString(3, origin);
            p.setString(4, destination);

            p.setDate(5, depDate);
            p.setTime(6, depTime);

            p.setDate(7, arrDate);
            p.setTime(8, arrTime);

            p.setInt(9, economyTotal);
            p.setInt(10, secondTotal);
            p.setInt(11, businessTotal);
            p.setInt(12, firstTotal);

            p.setBigDecimal(13, eco);
            p.setBigDecimal(14, second);
            p.setBigDecimal(15, business);
            p.setBigDecimal(16, first);

            p.setString(17, newImage);
            p.setInt(18, id);

            int rows = p.executeUpdate();

            if (rows == 0) {
                throw new Exception("Flight update failed.");
            }
        }

        response.sendRedirect("flights.jsp?updated=1");
        return;

    } catch (Exception e) {

        if (savedImage != null) {
            try {
                Files.deleteIfExists(savedImage);
            } catch (Exception ignored) {
            }
        }

        application.log("Flight update error", e);

        message = "Unable to update flight: " + e.getMessage();
    }
}
%>

<!DOCTYPE html>
<html>

<head>

    <title>Edit Flight</title>

    <link rel="stylesheet" href="../css/style.css">

    <style>

        .edit-panel {
            max-width: 850px;
            margin: 25px auto;
            padding: 25px;
        }

        .edit-panel label {
            display: block;
            margin: 14px 0 7px;
            font-weight: 600;
        }

        .edit-panel input {
            width: 100%;
            box-sizing: border-box;
        }

        .section-title {
            color: #123b66;
            margin-top: 25px;
            padding-bottom: 8px;
            border-bottom: 1px solid #dce3ec;
        }

        .image-section {
            padding: 18px;
            background: #f8fafc;
            border: 1px solid #dce3ec;
            border-radius: 9px;
        }

        .current-image {
            width: 100%;
            max-width: 400px;
            height: 220px;
            object-fit: cover;
            border-radius: 8px;
            display: block;
            margin: 12px 0;
        }

        .image-input {
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 6px;
            background: white;
        }

        .update-btn {
            background: #087bdf;
            color: white;
            border: 1px solid #0056b3;
            padding: 12px 25px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
        }

        .update-btn:hover {
            background: #0056b3;
        }

        .cancel-btn {
            display: inline-block;
            background: #6c757d;
            color: white;
            padding: 12px 25px;
            border-radius: 6px;
            text-decoration: none;
            margin-left: 8px;
        }

        .error-message {
            padding: 13px;
            color: #721c24;
            background: #f8d7da;
            border: 1px solid #dc3545;
            border-radius: 6px;
            margin-bottom: 20px;
        }

        .note {
            color: #64748b;
            font-size: 13px;
        }

    </style>

</head>

<body>

<%@ include file="../includes/admin_header.jspf" %>

<main class="container">

    <h1>Edit Flight Details</h1>

    <div class="panel edit-panel">

        <% if (!message.isEmpty()) { %>

            <div class="error-message">
                <%=esc(message)%>
            </div>

        <% } %>

        <form
            method="post"
            action="edit.jsp?id=<%=id%>"
            enctype="multipart/form-data"
        >

            <h3 class="section-title">Flight Information</h3>

            <label>Airline Company</label>
            <input type="text" name="airline"
                value="<%=esc(airline)%>" required>

            <label>Flight Number</label>
            <input type="text" name="flight_no"
                value="<%=esc(flightNo)%>" required>

            <label>From</label>
            <input type="text" name="origin"
                value="<%=esc(origin)%>" required>

            <label>To</label>
            <input type="text" name="destination"
                value="<%=esc(destination)%>" required>

            <label>Departure Date</label>
            <input type="date" name="departure_date"
                value="<%=esc(departureDate)%>" required>

            <label>Departure Time</label>
            <input type="time" name="departure_time"
                value="<%=esc(departureTime)%>" required>

            <label>Arrival Date</label>
            <input type="date" name="arrival_date"
                value="<%=esc(arrivalDate)%>" required>

            <label>Arrival Time</label>
            <input type="time" name="arrival_time"
                value="<%=esc(arrivalTime)%>" required>

            <h3 class="section-title">Plane Image</h3>

            <div class="image-section">

                <label>Current Plane Image</label>

                <img
                    id="imagePreview"
                    class="current-image"
                    src="<%=request.getContextPath()%>/<%=esc(planeImage)%>"
                    alt="Plane Image"
                    onerror="this.style.display='none';"
                >

                <label>Choose New Plane Image</label>

                <input
                    type="file"
                    name="plane_image"
                    id="planeImage"
                    class="image-input"
                    accept=".jpg,.jpeg,.png,.webp"
                >

                <p class="note">
                    JPG, JPEG, PNG or WEBP. Maximum size 5 MB.
                    Leave empty to keep the existing image.
                </p>

            </div>

            <h3 class="section-title">Ticket Prices</h3>

            <label>Economy Price</label>
            <input type="number" name="economy_price"
                step="0.01" min="0"
                value="<%=esc(economyPrice)%>" required>

            <label>Second Class Price</label>
            <input type="number" name="second_price"
                step="0.01" min="0"
                value="<%=esc(secondPrice)%>" required>

            <label>Business Class Price</label>
            <input type="number" name="business_price"
                step="0.01" min="0"
                value="<%=esc(businessPrice)%>" required>

            <label>First Class Price</label>
            <input type="number" name="first_price"
                step="0.01" min="0"
                value="<%=esc(firstPrice)%>" required>

            <h3 class="section-title">Seat Information</h3>

            <p class="note">
                Existing booked count: <b><%=bookedCount%></b>.
                Booked count will not be changed.
            </p>

            <label>Economy Seats</label>
            <input type="number" name="economy_total"
                min="0" value="<%=economyTotal%>" required>

            <label>Second Class Seats</label>
            <input type="number" name="second_total"
                min="0" value="<%=secondTotal%>" required>

            <label>Business Class Seats</label>
            <input type="number" name="business_total"
                min="0" value="<%=businessTotal%>" required>

            <label>First Class Seats</label>
            <input type="number" name="first_total"
                min="0" value="<%=firstTotal%>" required>

            <br><br>

            <button
                type="submit"
                name="action"
                value="update"
                class="update-btn"
            >
                Update Flight
            </button>

            <a href="flights.jsp" class="cancel-btn">
                Cancel
            </a>

        </form>

    </div>

</main>

<script>

const imageInput = document.getElementById("planeImage");

imageInput.addEventListener("change", function() {

    const file = this.files[0];

    if (!file) return;

    const allowed = [
        "image/jpeg",
        "image/png",
        "image/webp"
    ];

    if (!allowed.includes(file.type)) {
        alert("Select a JPG, PNG or WEBP image.");
        this.value = "";
        return;
    }

    if (file.size > 5 * 1024 * 1024) {
        alert("Image size must not exceed 5 MB.");
        this.value = "";
        return;
    }

    const preview = document.getElementById("imagePreview");

    preview.src = URL.createObjectURL(file);
    preview.style.display = "block";

});

</script>

</body>
</html>
