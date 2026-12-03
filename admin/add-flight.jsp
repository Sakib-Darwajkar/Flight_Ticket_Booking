
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="jakarta.servlet.http.Part" %>
<%@ page import="java.io.File" %>
<%@ page import="java.nio.file.Files" %>
<%@ page import="java.nio.file.Path" %>
<%@ page import="java.util.UUID" %>
<%@ page import="java.util.Locale" %>
<%@ include file="../includes/db.jspf" %>
<%@ include file="../includes/admin_guard.jspf" %>

<%
request.setCharacterEncoding("UTF-8");

String msg = "";
String msgClass = "success";

if ("POST".equalsIgnoreCase(request.getMethod())) {

    Path savedImage = null;

    try {

        // Get uploaded image
        Part imagePart = request.getPart("planeImage");

        if (imagePart == null || imagePart.getSize() == 0) {
            throw new Exception("Please select a plane image.");
        }

        // Validate image size (5 MB)
        if (imagePart.getSize() > 5 * 1024 * 1024) {
            throw new Exception("Image size must not exceed 5 MB.");
        }

        // Get image extension
        String originalName = imagePart.getSubmittedFileName();

        if (originalName == null || !originalName.contains(".")) {
            throw new Exception("Invalid image file.");
        }

        String extension = originalName.substring(
            originalName.lastIndexOf(".") + 1
        ).toLowerCase(Locale.ROOT);

        if (!extension.matches("jpg|jpeg|png|webp")) {
            throw new Exception("Only JPG, JPEG, PNG and WEBP images are allowed.");
        }

        // Validate image content type
        String contentType = imagePart.getContentType();

        if (contentType == null ||
            !(contentType.equalsIgnoreCase("image/jpeg") ||
              contentType.equalsIgnoreCase("image/png") ||
              contentType.equalsIgnoreCase("image/webp"))) {

            throw new Exception("Invalid image format.");
        }

        // Create unique image name
        String fileName = UUID.randomUUID().toString()
            + "." + extension;

        // Image storage path
        String relativePath = "images/plane/" + fileName;

        String realPath = application.getRealPath("/images/plane");

        if (realPath == null) {
            throw new Exception("Unable to locate images/plane folder.");
        }

        File uploadDir = new File(realPath);

        if (!uploadDir.exists() && !uploadDir.mkdirs()) {
            throw new Exception("Unable to create image folder.");
        }

        savedImage = new File(uploadDir, fileName).toPath();

        // Save image inside images/plane
        try (java.io.InputStream input = imagePart.getInputStream()) {
            Files.copy(input, savedImage);
        }

        // Insert flight into flights_new
        String sql = "INSERT INTO flights_new "
            + "(airline, flight_no, origin, destination, "
            + "departure_date, departure_time, arrival_date, arrival_time, "
            + "economy_total, second_total, business_total, first_total, "
            + "booked_count, economy_price, second_price, business_price, "
            + "first_price, plane_image) "
            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?, ?)";

        try (Connection c = getConnection();
             PreparedStatement p = c.prepareStatement(sql)) {

            // Flight details
            String[] values = {
                "airline",
                "flightNo",
                "origin",
                "destination",
                "depDate",
                "depTime",
                "arrDate",
                "arrTime"
            };

            for (int i = 0; i < values.length; i++) {

                String value = request.getParameter(values[i]);

                if (value == null || value.trim().isEmpty()) {
                    throw new Exception("Please fill in all flight details.");
                }

                p.setString(i + 1, value.trim());
            }

            // Seat quantities
            String[] seats = {
                "ecoSeats",
                "secondSeats",
                "businessSeats",
                "firstSeats"
            };

            for (int i = 0; i < seats.length; i++) {

                int count = Integer.parseInt(
                    request.getParameter(seats[i])
                );

                if (count < 0) {
                    throw new Exception("Seat count cannot be negative.");
                }

                p.setInt(9 + i, count);
            }

            // Ticket prices
            String[] prices = {
                "ecoPrice",
                "secondPrice",
                "businessPrice",
                "firstPrice"
            };

            for (int i = 0; i < prices.length; i++) {

                BigDecimal price = new BigDecimal(
                    request.getParameter(prices[i])
                );

                if (price.compareTo(BigDecimal.ZERO) < 0) {
                    throw new Exception("Price cannot be negative.");
                }

                p.setBigDecimal(13 + i, price);
            }

            // Store image path
            p.setString(17, relativePath);

            p.executeUpdate();
        }

        msg = "Flight added successfully with plane image.";

    } catch (Exception e) {

        // Delete uploaded image if database insertion fails
        if (savedImage != null) {
            try {
                Files.deleteIfExists(savedImage);
            } catch (Exception ignored) {
            }
        }

        msg = "Unable to add flight: " + e.getMessage();
        msgClass = "error";
    }
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Flight</title>
    <link rel="stylesheet" href="../css/style.css">
</head>

<body>

<%@ include file="../includes/admin_header.jspf" %>

<main class="container">

    <h1>Add new flight</h1>

    <% if (!msg.isEmpty()) { %>
        <p class="<%= msgClass %>"><%= esc(msg) %></p>
    <% } %>

    <form class="panel form-grid"
          method="post"
          enctype="multipart/form-data">

        <%
        String[][] fields = {
            {"Airline Company", "airline"},
            {"Flight Number", "flightNo"},
            {"From", "origin"},
            {"To", "destination"},
            {"Departure Date", "depDate"},
            {"Departure Time", "depTime"},
            {"Arrival Date", "arrDate"},
            {"Arrival Time", "arrTime"},
            {"Economy Seats", "ecoSeats"},
            {"Second Class Seats", "secondSeats"},
            {"Business Class Seats", "businessSeats"},
            {"First Class Seats", "firstSeats"},
            {"Economy Price", "ecoPrice"},
            {"Second Class Price", "secondPrice"},
            {"Business Class Price", "businessPrice"},
            {"First Class Price", "firstPrice"}
        };

        for (String[] f : fields) {

            String name = f[1];
            String type = "text";

            if (name.contains("Date")) {
                type = "date";
            } else if (name.contains("Time")) {
                type = "time";
            } else if (name.contains("Seats") ||
                       name.contains("Price")) {
                type = "number";
            }
        %>

            <div>
                <label><%= f[0] %></label>

                <input
                    type="<%= type %>"
                    name="<%= name %>"
                    <%= name.contains("Seats") ? "min='0' step='1'" : "" %>
                    <%= name.contains("Price") ? "min='0' step='0.01'" : "" %>
                    required
                >
            </div>

        <% } %>

        <!-- Plane Image Upload -->

        <div>
            <label for="planeImage">Plane Image</label>

            <input
                type="file"
                id="planeImage"
                name="planeImage"
                accept="image/jpeg,image/png,image/webp"
                required
            >

            <small>JPG, JPEG, PNG or WEBP (Maximum 5 MB)</small>
        </div>

        <!-- Image Preview -->

        <div>
            <label>Image Preview</label>

            <img
                id="imagePreview"
                alt="Plane Preview"
                style="display:none;
                       width:200px;
                       height:120px;
                       object-fit:cover;
                       border-radius:8px;
                       border:1px solid #ddd;"
            >
        </div>

        <div>
            <button type="submit">Save flight</button>
        </div>

    </form>

</main>

<script>

const imageInput = document.getElementById("planeImage");
const imagePreview = document.getElementById("imagePreview");

let previewURL = null;

imageInput.addEventListener("change", function () {

    const file = this.files[0];

    if (previewURL) {
        URL.revokeObjectURL(previewURL);
        previewURL = null;
    }

    if (!file) {
        imagePreview.style.display = "none";
        return;
    }

    const allowedTypes = [
        "image/jpeg",
        "image/png",
        "image/webp"
    ];

    if (!allowedTypes.includes(file.type)) {
        alert("Please select a JPG, PNG or WEBP image.");
        this.value = "";
        imagePreview.style.display = "none";
        return;
    }

    if (file.size > 5 * 1024 * 1024) {
        alert("Image size must not exceed 5 MB.");
        this.value = "";
        imagePreview.style.display = "none";
        return;
    }

    previewURL = URL.createObjectURL(file);

    imagePreview.src = previewURL;
    imagePreview.style.display = "block";

});

</script>

</body>
</html>
