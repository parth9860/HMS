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

@WebServlet("/billingController")
public class BillingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("pay".equals(action)) {
            int billId = Integer.parseInt(request.getParameter("bill_id"));
            String method = request.getParameter("payment_method");
            
            Connection conn = null;
            PreparedStatement pst = null;
            PreparedStatement pstAppt = null;
            
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false);
                
                // Update Bill
                String sql = "UPDATE bill SET payment_status='PAID', payment_method=? WHERE bill_id=?";
                pst = conn.prepareStatement(sql);
                pst.setString(1, method);
                pst.setInt(2, billId);
                pst.executeUpdate();
                
                // Find associated appointment and mark COMPLETED
                String sqlAppt = "UPDATE appointment SET status='COMPLETED' WHERE appointment_id = (SELECT appointment_id FROM bill WHERE bill_id=?)";
                pstAppt = conn.prepareStatement(sqlAppt);
                pstAppt.setInt(1, billId);
                pstAppt.executeUpdate();
                
                conn.commit();
                
                // Real app: Send success email containing PDF
                
                response.sendRedirect("billing.jsp?status=paid");
                
            } catch (Exception e) {
                if (conn != null) {
                    try { conn.rollback(); } catch (Exception ex) {}
                }
                e.printStackTrace();
                response.sendRedirect("billing.jsp?status=error");
            } finally {
                try {
                    if (pstAppt != null) pstAppt.close();
                    if (pst != null) pst.close();
                    if (conn != null) {
                        conn.setAutoCommit(true);
                        conn.close();
                    }
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
        }
    }
}
