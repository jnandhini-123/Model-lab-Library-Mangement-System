<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLIntegrityConstraintViolationException" %>
<%@ page import="com.library.util.DBConnection" %>
<%
    if (session.getAttribute("username") != null) {
        response.sendRedirect("home.jsp");
        return;
    }

    String message = "";
    String messageType = "";

    String msgParam = request.getParameter("msg");
    if (msgParam != null && !msgParam.trim().isEmpty()) {
        message = msgParam;
        messageType = "success";
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");

        if ("register".equals(action)) {
            String username = request.getParameter("regUsername");
            String password = request.getParameter("regPassword");

            if (username != null && password != null && !username.trim().isEmpty() && !password.trim().isEmpty()) {
                Connection con = null;
                PreparedStatement ps = null;
                try {
                    con = DBConnection.getConnection();
                    ps = con.prepareStatement("INSERT INTO users(username, password) VALUES(?, ?)");
                    ps.setString(1, username.trim());
                    ps.setString(2, password.trim());
                    ps.executeUpdate();
                    message = "Registration successful. Please login.";
                    messageType = "success";
                } catch (SQLIntegrityConstraintViolationException e) {
                    message = "Username already exists.";
                    messageType = "error";
                } catch (Exception e) {
                    message = "Registration failed due to server error.";
                    messageType = "error";
                } finally {
                    if (ps != null) {
                        try { ps.close(); } catch (Exception ex) { }
                    }
                    if (con != null) {
                        try { con.close(); } catch (Exception ex) { }
                    }
                }
            } else {
                message = "Please enter username and password for registration.";
                messageType = "error";
            }
        } else if ("login".equals(action)) {
            String username = request.getParameter("loginUsername");
            String password = request.getParameter("loginPassword");

            if (username != null && password != null && !username.trim().isEmpty() && !password.trim().isEmpty()) {
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                try {
                    con = DBConnection.getConnection();
                    ps = con.prepareStatement("SELECT id, username FROM users WHERE username = ? AND password = ?");
                    ps.setString(1, username.trim());
                    ps.setString(2, password.trim());
                    rs = ps.executeQuery();

                    if (rs.next()) {
                        session.setAttribute("userId", rs.getInt("id"));
                        session.setAttribute("username", rs.getString("username"));
                        response.sendRedirect("home.jsp?msg=Login+successful");
                        return;
                    } else {
                        message = "Invalid username or password.";
                        messageType = "error";
                    }
                } catch (Exception e) {
                    message = "Login failed due to server error.";
                    messageType = "error";
                } finally {
                    if (rs != null) {
                        try { rs.close(); } catch (Exception ex) { }
                    }
                    if (ps != null) {
                        try { ps.close(); } catch (Exception ex) { }
                    }
                    if (con != null) {
                        try { con.close(); } catch (Exception ex) { }
                    }
                }
            } else {
                message = "Please enter username and password to login.";
                messageType = "error";
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Library Management System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h1>Library Management System</h1>
        <p>A mini full-stack style app using JSP + JDBC + MySQL.</p>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= messageType %>"><%= message %></div>
        <% } %>

        <div class="row">
            <div class="card inner-card">
                <h3>User Login</h3>
                <form method="post" action="index.jsp">
                    <input type="hidden" name="action" value="login">
                    <input type="text" name="loginUsername" placeholder="Username" required>
                    <input type="password" name="loginPassword" placeholder="Password" required>
                    <button type="submit">Login</button>
                </form>
            </div>

            <div class="card inner-card">
                <h3>User Registration</h3>
                <form method="post" action="index.jsp">
                    <input type="hidden" name="action" value="register">
                    <input type="text" name="regUsername" placeholder="Username" required>
                    <input type="password" name="regPassword" placeholder="Password" required>
                    <button type="submit">Register</button>
                </form>
            </div>
        </div>
    </div>
</div>
</body>
</html>
