<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("index.jsp?msg=Please+login+first");
        return;
    }

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Home - Library Management</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <div class="card">
        <h2>Welcome, <%= session.getAttribute("username") %></h2>

        <% if (msg != null && !msg.trim().isEmpty()) { %>
            <div class="message success"><%= msg %></div>
        <% } %>

        <div class="nav">
            <a class="btn" href="addBook.jsp">Add Book</a>
            <a class="btn" href="viewBooks.jsp">View Books</a>
            <a class="btn btn-danger" href="logout.jsp">Logout</a>
        </div>

        <p>Use the buttons above to manage your library.</p>
    </div>
</div>
</body>
</html>
