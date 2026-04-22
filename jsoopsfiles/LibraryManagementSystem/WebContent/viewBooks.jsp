<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.library.util.DBConnection" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("index.jsp?msg=Please+login+first");
        return;
    }

    String message = "";
    String messageType = "";

    String msgParam = request.getParameter("msg");
    if (msgParam != null && !msgParam.trim().isEmpty()) {
        message = msgParam;
        messageType = "success";
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Books</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h2>All Books</h2>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= messageType %>"><%= message %></div>
        <% } %>

        <div class="nav">
            <a class="btn" href="addBook.jsp">Add New Book</a>
            <a class="btn" href="home.jsp">Back to Home</a>
        </div>

        <table class="table">
            <thead>
            <tr>
                <th>ID</th>
                <th>Book Name</th>
                <th>Actions</th>
            </tr>
            </thead>
            <tbody>
            <%
                try {
                    con = DBConnection.getConnection();
                    ps = con.prepareStatement("SELECT id, name FROM books ORDER BY id DESC");
                    rs = ps.executeQuery();

                    boolean hasData = false;
                    while (rs.next()) {
                        hasData = true;
            %>
                <tr>
                    <td><%= rs.getInt("id") %></td>
                    <td><%= rs.getString("name") %></td>
                    <td>
                        <a class="btn" href="updateBook.jsp?id=<%= rs.getInt("id") %>">Update</a>
                        <a class="btn btn-danger" href="deleteBook.jsp?id=<%= rs.getInt("id") %>">Delete</a>
                    </td>
                </tr>
            <%
                    }
                    if (!hasData) {
            %>
                <tr>
                    <td colspan="3">No books found.</td>
                </tr>
            <%
                    }
                } catch (Exception e) {
            %>
                <tr>
                    <td colspan="3">Error loading books.</td>
                </tr>
            <%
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
            %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
