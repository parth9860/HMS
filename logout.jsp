<%@ page session="true" %>
<%
    // Invalidate the active session to log out
    session.invalidate();
    // Redirect to login page
    response.sendRedirect("index.html");
%>
