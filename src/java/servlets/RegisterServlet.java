package servlets;

import utils.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/registerPatient")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String username = request.getParameter("username");
        String pass = request.getParameter("password");
        String fullName = request.getParameter("full_name");
        String dob = request.getParameter("dob");
        String gender = request.getParameter("gender");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        Connection conn = null;
        PreparedStatement pstUser = null;
        PreparedStatement pstPatient = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); 
            
            // 1. Insert user_login
            String sqlUser = "INSERT INTO user_login (username, password, role) VALUES (?, ?, 'PATIENT')";
            pstUser = conn.prepareStatement(sqlUser);
            pstUser.setString(1, username);
            pstUser.setString(2, pass);
            pstUser.executeUpdate();
            
            // 2. Insert patient
            String sqlPatient = "INSERT INTO patient (username, full_name, dob, gender, email, phone) VALUES (?, ?, ?, ?, ?, ?)";
            pstPatient = conn.prepareStatement(sqlPatient);
            pstPatient.setString(1, username);
            pstPatient.setString(2, fullName);
            pstPatient.setString(3, dob);
            pstPatient.setString(4, gender);
            pstPatient.setString(5, email);
            pstPatient.setString(6, phone);
            pstPatient.executeUpdate();
            
            conn.commit(); 
            
            // Redirect to login with success flag
            response.sendRedirect("index.html?registered=1");
            
        } catch (Exception e) {
            if (conn != null) {
                try { conn.rollback(); } catch (Exception ex) {}
            }
            e.printStackTrace();
            response.sendRedirect("register.jsp?status=error");
        } finally {
            try {
                if (pstPatient != null) pstPatient.close();
                if (pstUser != null) pstUser.close();
                if (conn != null) { conn.setAutoCommit(true); conn.close(); }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
    }
}
