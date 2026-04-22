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

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String updatedName = request.getParameter("bookName");

        if (updatedName != null && !updatedName.trim().isEmpty()) {
            Connection con = null;
            PreparedStatement ps = null;
            try {
                con = DBConnection.getConnection();
                ps = con.prepareStatement("UPDATE books SET name = ? WHERE id = ?");
                ps.setString(1, updatedName.trim());
                ps.setInt(2, bookId);

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    response.sendRedirect("viewBooks.jsp?msg=Book+updated+successfully");
                    return;
                } else {
                    message = "Book not found.";
                    messageType = "error";
                }
            } catch (Exception e) {
                message = "Error while updating book.";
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

    Connection conView = null;
    PreparedStatement psView = null;
    ResultSet rs = null;

    try {
        conView = DBConnection.getConnection();
        psView = conView.prepareStatement("SELECT name FROM books WHERE id = ?");
        psView.setInt(1, Integer.parseInt(idParam));
        rs = psView.executeQuery();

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
        if (psView != null) {
            try { psView.close(); } catch (Exception ex) { }
        }
        if (conView != null) {
            try { conView.close(); } catch (Exception ex) { }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Book</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h2>Update Book</h2>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= messageType %>"><%= message %></div>
        <% } %>

        <form method="post" action="updateBook.jsp?id=<%= bookId %>">
            <input type="text" name="bookName" value="<%= bookName %>" required>
            <button type="submit">Update Book</button>
            <a class="btn" href="viewBooks.jsp">Back to Books</a>
        </form>
    </div>
</div>
</body>
</html>
