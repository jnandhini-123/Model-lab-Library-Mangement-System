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
    String idParam = request.getParameter("id");
    int bookId;
    String bookName = "";

    if (idParam == null || idParam.trim().isEmpty()) {
        response.sendRedirect("viewBooks.jsp?msg=Invalid+book+id");
        return;
    }

    try {
        bookId = Integer.parseInt(idParam);
    } catch (Exception e) {
        response.sendRedirect("viewBooks.jsp?msg=Invalid+book+id");
        return;
    }

    Connection conFetch = null;
    PreparedStatement psFetch = null;
    ResultSet rs = null;
    try {
        conFetch = DBConnection.getConnection();
        psFetch = conFetch.prepareStatement("SELECT name FROM books WHERE id = ?");
        psFetch.setInt(1, bookId);
        rs = psFetch.executeQuery();

        if (rs.next()) {
            bookName = rs.getString("name");
        } else {
            response.sendRedirect("viewBooks.jsp?msg=Book+not+found");
            return;
        }
    } catch (Exception e) {
        message = "Error loading book details.";
        messageType = "error";
    } finally {
        if (rs != null) {
            try { rs.close(); } catch (Exception ex) { }
        }
        if (psFetch != null) {
            try { psFetch.close(); } catch (Exception ex) { }
        }
        if (conFetch != null) {
            try { conFetch.close(); } catch (Exception ex) { }
        }
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        Connection conDelete = null;
        PreparedStatement psDelete = null;
        try {
            conDelete = DBConnection.getConnection();
            psDelete = conDelete.prepareStatement("DELETE FROM books WHERE id = ?");
            psDelete.setInt(1, bookId);

            int rows = psDelete.executeUpdate();
            if (rows > 0) {
                response.sendRedirect("viewBooks.jsp?msg=Book+deleted+successfully");
                return;
            } else {
                message = "Book not found.";
                messageType = "error";
            }
        } catch (Exception e) {
            message = "Error while deleting book.";
            messageType = "error";
        } finally {
            if (psDelete != null) {
                try { psDelete.close(); } catch (Exception ex) { }
            }
            if (conDelete != null) {
                try { conDelete.close(); } catch (Exception ex) { }
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Delete Book</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h2>Delete Book</h2>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= messageType %>"><%= message %></div>
        <% } %>

        <p>Are you sure you want to delete this book?</p>
        <p><strong>ID:</strong> <%= bookId %></p>
        <p><strong>Name:</strong> <%= bookName %></p>

        <form method="post" action="deleteBook.jsp?id=<%= bookId %>">
            <button type="submit" class="btn btn-danger">Confirm Delete</button>
            <a class="btn" href="viewBooks.jsp">Cancel</a>
        </form>
    </div>
</div>
</body>
</html>
