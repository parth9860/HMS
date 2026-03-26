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

@WebServlet("/doctorController")
public class DoctorServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("add".equals(action)) {
            String username = request.getParameter("username");
            String fullName = request.getParameter("full_name");
            String specialization = request.getParameter("specialization");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String availability = request.getParameter("availability");
            double fee = Double.parseDouble(request.getParameter("fee"));
            
            Connection conn = null;
            PreparedStatement pstUser = null;
            PreparedStatement pstDoctor = null;
            
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false); // Enable transactional integrity
                
                // 1. Insert into user_login first
                String sqlUser = "INSERT INTO user_login (username, password, role) VALUES (?, ?, 'DOCTOR')";
                pstUser = conn.prepareStatement(sqlUser);
                pstUser.setString(1, username);
                pstUser.setString(2, "doc123"); 
                pstUser.executeUpdate();
                
                // 2. Insert into doctor
                String sqlDoc = "INSERT INTO doctor (username, full_name, specialization, email, phone, availability, consultation_fee) VALUES (?, ?, ?, ?, ?, ?, ?)";
                pstDoctor = conn.prepareStatement(sqlDoc);
                pstDoctor.setString(1, username);
                pstDoctor.setString(2, fullName);
                pstDoctor.setString(3, specialization);
                pstDoctor.setString(4, email);
                pstDoctor.setString(5, phone);
                pstDoctor.setString(6, availability);
                pstDoctor.setDouble(7, fee);
                pstDoctor.executeUpdate();
                
                conn.commit();
                
                response.sendRedirect("doctors.jsp?status=success");
                
            } catch (Exception e) {
                if (conn != null) {
                    try { conn.rollback(); } catch (Exception ex) {}
                }
                e.printStackTrace();
                response.sendRedirect("doctors.jsp?status=error");
            } finally {
                try {
                    if (pstDoctor != null) pstDoctor.close();
                    if (pstUser != null) pstUser.close();
                    if (conn != null) {
                        conn.setAutoCommit(true);
                        conn.close();
                    }
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
        } else if ("delete".equals(action)) {
            String doctorId = request.getParameter("doctor_id");
            String username = request.getParameter("username");
            
            Connection conn = null;
            PreparedStatement pstDoctor = null;
            PreparedStatement pstUser = null;
            
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false);
                
                String sqlDoc = "DELETE FROM doctor WHERE doctor_id=?";
                pstDoctor = conn.prepareStatement(sqlDoc);
                pstDoctor.setInt(1, Integer.parseInt(doctorId));
                pstDoctor.executeUpdate();
                
                String sqlUser = "DELETE FROM user_login WHERE username=? AND role='DOCTOR'";
                pstUser = conn.prepareStatement(sqlUser);
                pstUser.setString(1, username);
                pstUser.executeUpdate();
                
                conn.commit();
                response.sendRedirect("doctors.jsp?status=deleted");
            } catch (Exception e) {
                if (conn != null) { try { conn.rollback(); } catch (Exception ex) {} }
                e.printStackTrace();
                response.sendRedirect("doctors.jsp?status=error");
            } finally {
                try {
                    if (pstDoctor != null) pstDoctor.close();
                    if (pstUser != null) pstUser.close();
                    if (conn != null) { conn.setAutoCommit(true); conn.close(); }
                } catch (Exception ex) { ex.printStackTrace(); }
            }
            
        } else if ("update".equals(action)) {
            String doctorId = request.getParameter("doctor_id");
            String fullName = request.getParameter("full_name");
            String specialization = request.getParameter("specialization");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String availability = request.getParameter("availability");
            double fee = Double.parseDouble(request.getParameter("fee"));
            
            Connection conn = null;
            PreparedStatement pstDoctor = null;
            
            try {
                conn = DBConnection.getConnection();
                String sqlDoc = "UPDATE doctor SET full_name=?, specialization=?, email=?, phone=?, availability=?, consultation_fee=? WHERE doctor_id=?";
                pstDoctor = conn.prepareStatement(sqlDoc);
                pstDoctor.setString(1, fullName);
                pstDoctor.setString(2, specialization);
                pstDoctor.setString(3, email);
                pstDoctor.setString(4, phone);
                pstDoctor.setString(5, availability);
                pstDoctor.setDouble(6, fee);
                pstDoctor.setInt(7, Integer.parseInt(doctorId));
                pstDoctor.executeUpdate();
                
                response.sendRedirect("doctors.jsp?status=updated");
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("doctors.jsp?status=error");
            } finally {
                try {
                    if (pstDoctor != null) pstDoctor.close();
                    if (conn != null) conn.close();
                } catch (Exception ex) { ex.printStackTrace(); }
            }
        }
    }
}
