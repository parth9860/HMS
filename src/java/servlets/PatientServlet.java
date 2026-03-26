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

@WebServlet("/patientController")
public class PatientServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("add".equals(action)) {
            String username = request.getParameter("username");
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
                conn.setAutoCommit(false); // Enable transactional integrity
                
                // 1. Insert into user_login first
                String sqlUser = "INSERT INTO user_login (username, password, role) VALUES (?, ?, 'PATIENT')";
                pstUser = conn.prepareStatement(sqlUser);
                pstUser.setString(1, username);
                pstUser.setString(2, "patient123"); // Default pass, should be user defined/emailed
                pstUser.executeUpdate();
                
                // 2. Insert into patient
                String sqlPatient = "INSERT INTO patient (username, full_name, dob, gender, email, phone) VALUES (?, ?, ?, ?, ?, ?)";
                pstPatient = conn.prepareStatement(sqlPatient);
                pstPatient.setString(1, username);
                pstPatient.setString(2, fullName);
                pstPatient.setString(3, dob);
                pstPatient.setString(4, gender);
                pstPatient.setString(5, email);
                pstPatient.setString(6, phone);
                pstPatient.executeUpdate();
                
                conn.commit(); // Commit transaction
                
                // Redirect back with success flag
                response.sendRedirect("patients.jsp?status=success");
                
            } catch (Exception e) {
                if (conn != null) {
                    try { conn.rollback(); } catch (Exception ex) {}
                }
                e.printStackTrace();
                response.sendRedirect("patients.jsp?status=error");
            } finally {
                try {
                    if (pstPatient != null) pstPatient.close();
                    if (pstUser != null) pstUser.close();
                    if (conn != null) {
                        conn.setAutoCommit(true);
                        conn.close();
                    }
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
        }
        else if ("delete".equals(action)) {
            String patientId = request.getParameter("patient_id");
            String username = request.getParameter("username");
            
            Connection conn = null;
            PreparedStatement pstPatient = null;
            PreparedStatement pstUser = null;
            
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false);
                
                String sqlDoc = "DELETE FROM patient WHERE patient_id=?";
                pstPatient = conn.prepareStatement(sqlDoc);
                pstPatient.setInt(1, Integer.parseInt(patientId));
                pstPatient.executeUpdate();
                
                String sqlUser = "DELETE FROM user_login WHERE username=? AND role='PATIENT'";
                pstUser = conn.prepareStatement(sqlUser);
                pstUser.setString(1, username);
                pstUser.executeUpdate();
                
                conn.commit();
                response.sendRedirect("patients.jsp?status=deleted");
            } catch (Exception e) {
                if (conn != null) { try { conn.rollback(); } catch (Exception ex) {} }
                e.printStackTrace();
                response.sendRedirect("patients.jsp?status=error");
            } finally {
                try {
                    if (pstPatient != null) pstPatient.close();
                    if (pstUser != null) pstUser.close();
                    if (conn != null) { conn.setAutoCommit(true); conn.close(); }
                } catch (Exception ex) { ex.printStackTrace(); }
            }
            
        } else if ("update".equals(action)) {
            String patientId = request.getParameter("patient_id");
            String fullName = request.getParameter("full_name");
            String dob = request.getParameter("dob");
            String gender = request.getParameter("gender");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            
            Connection conn = null;
            PreparedStatement pstPatient = null;
            
            try {
                conn = DBConnection.getConnection();
                String sqlUpdate = "UPDATE patient SET full_name=?, dob=?, gender=?, email=?, phone=? WHERE patient_id=?";
                pstPatient = conn.prepareStatement(sqlUpdate);
                pstPatient.setString(1, fullName);
                pstPatient.setString(2, dob);
                pstPatient.setString(3, gender);
                pstPatient.setString(4, email);
                pstPatient.setString(5, phone);
                pstPatient.setInt(6, Integer.parseInt(patientId));
                pstPatient.executeUpdate();
                
                response.sendRedirect("patients.jsp?status=updated");
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("patients.jsp?status=error");
            } finally {
                try {
                    if (pstPatient != null) pstPatient.close();
                    if (conn != null) conn.close();
                } catch (Exception ex) { ex.printStackTrace(); }
            }
        }
    }
}
