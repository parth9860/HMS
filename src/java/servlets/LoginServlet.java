package servlets;

import utils.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String user = request.getParameter("username");
        String pass = request.getParameter("password");
        String selectedRole = request.getParameter("role");
        
        Connection conn = null;
        PreparedStatement pstUser = null; // Changed from pst to pstUser
        ResultSet rsUser = null; // Changed from rs to rsUser

        try {
            conn = DBConnection.getConnection();
            String sqlUser = "SELECT * FROM user_login WHERE username=? AND role=? AND status='ACTIVE'"; // Modified SQL
            pstUser = conn.prepareStatement(sqlUser);
            pstUser.setString(1, user);
            pstUser.setString(2, selectedRole); // Use selectedRole here
            
            rsUser = pstUser.executeQuery(); // Use rsUser

            if (rsUser.next()) { // Use rsUser
                String dbPassword = rsUser.getString("password"); // Get password from DB
                String role = rsUser.getString("role"); // Get role from DB
                String hashedInput = hashSHA256(pass);
                
                // Check if user input matches either plaintext or SHA-256 hash
                if (dbPassword.equals(pass) || dbPassword.equals(hashedInput)) {
                    // Validations passed
                    HttpSession session = request.getSession();
                    session.setAttribute("user", user);
                    session.setAttribute("role", role);
                
                    // Redirect based on role
                    if ("ADMIN".equals(role)) {
                        response.sendRedirect("dashboard.jsp");
                    } else if ("DOCTOR".equals(role)) {
                        response.sendRedirect("doctor_panel.jsp"); // Active panel
                    } else {
                        response.sendRedirect("patient_panel.jsp"); // Active panel
                    }
                } else {
                    // Invalid credentials (password mismatch)
                    response.sendRedirect("index.html?error=1");
                }
            } else {
                // Invalid credentials (username/role/status mismatch)
                response.sendRedirect("index.html?error=1");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.html?error=exception");
        } finally {
            try {
                if (rsUser != null) rsUser.close(); // Use rsUser
                if (pstUser != null) pstUser.close(); // Use pstUser
                if (conn != null) conn.close();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
    }
    
    private String hashSHA256(String base) {
        try {
            java.security.MessageDigest digest = java.security.MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(base.getBytes("UTF-8"));
            StringBuilder hexString = new StringBuilder();

            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if(hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch(Exception ex){
            return "";
        }
    }
}
