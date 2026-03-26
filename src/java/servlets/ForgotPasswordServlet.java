package servlets;

import utils.DBConnection;
import java.io.IOException;
import java.io.PrintWriter;
import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Properties;
import java.util.Random;
import javax.mail.Message;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/ForgotPasswordServlet")
public class ForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String action = request.getParameter("action");
        if (action == null) {
            out.write("{\"success\": false, \"message\": \"Invalid action.\"}");
            return;
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();

            if ("sendOTP".equals(action)) {
                handleSendOTP(request, out, conn);
            } else if ("verifyOTP".equals(action)) {
                handleVerifyOTP(request, out, conn);
            } else if ("resetPassword".equals(action)) {
                handleResetPassword(request, out, conn);
            } else {
                out.write("{\"success\": false, \"message\": \"Unknown action.\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            String safeMsg = (e.getMessage() != null) ? e.getMessage().replace("\\", "\\\\").replace("\"", "\\\"") : "Unknown error";
            out.write("{\"success\": false, \"message\": \"Server Exception: " + safeMsg + "\"}");
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ex) {}
        }
    }

    private void handleSendOTP(HttpServletRequest request, PrintWriter out, Connection conn) throws Exception {
        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String contact = request.getParameter("contact");

        String tableName = "admin";
        String contactCol = "email"; // admins might only have emails.
        if ("DOCTOR".equals(role)) { tableName = "doctor"; }
        else if ("PATIENT".equals(role)) { tableName = "patient"; }

        // Determine if contact is email or phone (basic check)
        if (contact.matches("\\d+")) {
            contactCol = "phone";
        }

        String sqlCheck = "SELECT * FROM " + tableName + " WHERE username=? AND " + contactCol + "=?";
        try (PreparedStatement pst = conn.prepareStatement(sqlCheck)) {
            pst.setString(1, username);
            pst.setString(2, contact);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    // Generate 6-digit OTP
                    String otp = String.format("%06d", new Random().nextInt(999999));
                    
                    // Actually Send Email if contact is an email address
                    if (contactCol.equals("email")) {
                        try {
                            sendEmail(request, contact, otp);
                            System.out.println("Smtp sent successfully to " + contact);
                        } catch (Exception mailEx) {
                            mailEx.printStackTrace();
                            out.write("{\"success\": false, \"message\": \"Failed to send email. Check SMTP credentials.\"}");
                            return;
                        }
                    } else {
                        System.out.println("Sending SMS OTP " + otp + " to " + contact); // SMS dummy
                    }

                    // Save OTP to DB with 5 min expiry
                    String sqlUpdate = "UPDATE user_login SET otp_code=?, otp_expiry=DATE_ADD(NOW(), INTERVAL 5 MINUTE) WHERE username=? AND role=?";
                    try (PreparedStatement pstUpdate = conn.prepareStatement(sqlUpdate)) {
                        pstUpdate.setString(1, otp);
                        pstUpdate.setString(2, username);
                        pstUpdate.setString(3, role);
                        int rows = pstUpdate.executeUpdate();
                        if (rows > 0) {
                            out.write("{\"success\": true, \"message\": \"OTP sent securely.\"}");
                        } else {
                            out.write("{\"success\": false, \"message\": \"User not found in auth portal.\"}");
                        }
                    }
                } else {
                    out.write("{\"success\": false, \"message\": \"Invalid username or contact information.\"}");
                }
            }
        }
    }

    private void handleVerifyOTP(HttpServletRequest request, PrintWriter out, Connection conn) throws Exception {
        String username = request.getParameter("username");
        String otp = request.getParameter("otp");

        String sql = "SELECT * FROM user_login WHERE username=? AND otp_code=? AND otp_expiry >= NOW()";
        try (PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, username);
            pst.setString(2, otp);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    out.write("{\"success\": true, \"message\": \"OTP Verified.\"}");
                } else {
                    out.write("{\"success\": false, \"message\": \"OTP is invalid or expired.\"}");
                }
            }
        }
    }

    private void handleResetPassword(HttpServletRequest request, PrintWriter out, Connection conn) throws Exception {
        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String newPassword = request.getParameter("newPassword");

        // Hash the new password using SHA-256 for security
        String hashedPassword = hashSHA256(newPassword);

        String sql = "UPDATE user_login SET password=?, otp_code=NULL, otp_expiry=NULL WHERE username=? AND role=?";
        try (PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, hashedPassword); // storing the hash
            pst.setString(2, username);
            pst.setString(3, role);
            int rows = pst.executeUpdate();
            if (rows > 0) {
                out.write("{\"success\": true, \"message\": \"Password securely updated.\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"Failed to update password.\"}");
            }
        }
    }
    
    // Helper to bypass resource closing issue in nested try for older Java
    private int pstUpdate(PreparedStatement pst) throws Exception {
        return pst.executeUpdate();
    }

    private String hashSHA256(String base) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(base.getBytes("UTF-8"));
            StringBuilder hexString = new StringBuilder();

            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if(hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch(Exception ex){
            throw new RuntimeException(ex);
        }
    }

    private void sendEmail(HttpServletRequest request, String toEmail, String otp) throws Exception {
        Properties emailProps = new Properties();
        try {
            // Using absolute path to guarantee reading outside of Eclipse WTP virtual deployment
            String path = "d:/internship_antigravity/HMS/WEB-INF/email.properties";
            emailProps.load(new java.io.FileInputStream(path));
        } catch (Exception e) {
            System.out.println("Could not load email.properties from absolute path");
        }
        
        final String username = emailProps.getProperty("email.username", "your_email@gmail.com"); 
        final String password = emailProps.getProperty("email.password", "your_app_password");    
        
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        
        Session session = Session.getInstance(props,
          new javax.mail.Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(username, password);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(username));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject("MediCore HMS - Security OTP");
        message.setText("Dear User,\n\nYour strict Security OTP for password reset is: " + otp + "\n\nIt is valid for 5 minutes. Do not share this code with anyone.\n\nBest Regards,\nMediCore HMS Team");

        Transport.send(message);
    }
}
