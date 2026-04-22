<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="com.library.util.DBConnection" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("index.jsp?msg=Please+login+first");
        return;
    }

    String message = "";
    String messageType = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String bookName = request.getParameter("bookName");

        if (bookName != null && !bookName.trim().isEmpty()) {
            Connection con = null;
            PreparedStatement ps = null;
            try {
                con = DBConnection.getConnection();
                ps = con.prepareStatement("INSERT INTO books(name) VALUES(?)");
                ps.setString(1, bookName.trim());

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    message = "Book added successfully.";
                    messageType = "success";
                } else {
                    message = "Book could not be added.";
                    messageType = "error";
                }
            } catch (Exception e) {
                message = "Error while adding book.";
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
            message = "Book name is required.";
            messageType = "error";
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Book</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h2>Add Book</h2>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= messageType %>"><%= message %></div>
        <% } %>

        <form method="post" action="addBook.jsp">
            <input type="text" name="bookName" placeholder="Enter book name" required>
            <button type="submit">Add Book</button>
            <a class="btn" href="home.jsp">Back to Home</a>
        </form>
    </div>
</div>
</body>
</html>
