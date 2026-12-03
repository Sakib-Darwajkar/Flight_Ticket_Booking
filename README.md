FLIGHT BOOKING SYSTEM — NO MAVEN
=================================

TECHNOLOGIES
HTML5, CSS3, JavaScript, JSP, JDBC, MySQL 8, Apache Tomcat 11.
This project does NOT use Maven and does NOT contain Servlet classes.

IMPORTANT SETUP
1. Install JDK 17 or later and Apache Tomcat 11.
2. Install MySQL Server and MySQL Workbench.
3. Download MySQL Connector/J from:
   https://dev.mysql.com/downloads/connector/j/
4. Copy mysql-connector-j-*.jar into WEB-INF/lib/.
5. Open database/flightticketbook.sql in MySQL Workbench and execute it.
6. Open includes/db.jspf and replace 1234 with your MySQL root password.
7. Copy the complete Flight_Ticket_Booking_Project folder into:
   C:\Program Files\Apache Software Foundation\Tomcat 11.0\webapps\
8. Start Tomcat using bin\startup.bat (or run catalina.bat run).
9. Open http://localhost:8080/Flight_Ticket_Booking_Project/

DEFAULT ADMIN
Username: admin
Password: admin123

PASSENGER
Register a new account at /auth/register.jsp and then log in.

NOTES
- Payment is a simulated academic demo only. No real payment is processed.
- Images in the homepage use remote Unsplash URLs and need internet access.
- This is a learning-project baseline. Before public deployment, configure a dedicated
  database user, HTTPS, stronger password hashing (e.g. BCrypt), CSRF protection,
  secure file upload handling, booking expiry/locking, and comprehensive validation.
- Tomcat 11 requires Jakarta-compatible runtime. This project uses JSP pages and JDBC
  directly, with no custom Servlet classes.
- The flight search and booking workflow is intended for local academic demonstration.
