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

@WebServlet("/appointmentController")
public class AppointmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("book".equals(action)) {
            int patientId = Integer.parseInt(request.getParameter("patient_id"));
            int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
            String date = request.getParameter("appointment_date");
            String time = request.getParameter("appointment_time");
            String symptoms = request.getParameter("symptoms");
            
            Connection conn = null;
            PreparedStatement pst = null;
            
            try {
                conn = DBConnection.getConnection();
                
                String sql = "INSERT INTO appointment (patient_id, doctor_id, appointment_date, appointment_time, symptoms, status) VALUES (?, ?, ?, ?, ?, 'PENDING')";
                pst = conn.prepareStatement(sql);
                pst.setInt(1, patientId);
                pst.setInt(2, doctorId);
                pst.setString(3, date);
                pst.setString(4, time);
                pst.setString(5, symptoms);
                
                pst.executeUpdate();
                
                // Real app: Send SMS/Email confirmation here via API handling method
                
                response.sendRedirect("appointments.jsp?status=success");
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("appointments.jsp?status=error");
            } finally {
                try {
                    if (pst != null) pst.close();
                    if (conn != null) conn.close();
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
        } else if ("book_patient".equals(action)) {
            int patientId = Integer.parseInt(request.getParameter("patient_id"));
            int doctorId = Integer.parseInt(request.getParameter("doctor_id"));
            String date = request.getParameter("appointment_date");
            String time = request.getParameter("appointment_time");
            String symptoms = request.getParameter("symptoms");
            
            Connection conn = null;
            PreparedStatement pst = null;
            
            try {
                conn = DBConnection.getConnection();
                
                String sql = "INSERT INTO appointment (patient_id, doctor_id, appointment_date, appointment_time, symptoms, status) VALUES (?, ?, ?, ?, ?, 'PENDING')";
                pst = conn.prepareStatement(sql);
                pst.setInt(1, patientId);
                pst.setInt(2, doctorId);
                pst.setString(3, date);
                pst.setString(4, time);
                pst.setString(5, symptoms);
                
                pst.executeUpdate();
                response.sendRedirect("patient_panel.jsp?status=booked");
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("patient_panel.jsp?status=error");
            } finally {
                try { if (pst != null) pst.close(); if (conn != null) conn.close(); } catch (Exception ex) { ex.printStackTrace(); }
            }
        }
    }
}
