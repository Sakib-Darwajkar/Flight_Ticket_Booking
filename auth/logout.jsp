<%
session.invalidate();
response.sendRedirect(request.getContextPath()+"/auth/login.jsp");
%>