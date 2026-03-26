<%@ page import="java.sql.*, utils.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Doctor Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .doctor-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
            padding-bottom: 30px;
        }

        .doctor-card {
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            position: relative;
            overflow: hidden;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        /* Hover lift effect */
        .doctor-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 45px rgba(0, 123, 255, 0.15);
            border-color: rgba(0, 123, 255, 0.3);
        }

        .doc-profile-img {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            object-fit: cover;
            border: 4px solid white;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            margin-bottom: 15px;
            transition: transform 0.3s ease;
        }

        .doctor-card:hover .doc-profile-img {
            transform: scale(1.05);
        }

        .doc-name {
            font-size: 1.2rem;
            color: var(--text-main);
            margin-bottom: 5px;
        }

        .doc-spec {
            color: var(--primary);
            font-size: 0.9rem;
            font-weight: 500;
            background: rgba(0, 123, 255, 0.1);
            padding: 4px 12px;
            border-radius: 20px;
            margin-bottom: 15px;
        }

        .doc-details {
            width: 100%;
            text-align: left;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px solid var(--border);
        }

        .doc-info-row {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 8px;
            font-size: 0.85rem;
            color: var(--text-muted);
        }

        .doc-info-row i {
            color: var(--secondary);
            width: 15px;
            text-align: center;
        }

        .card-actions {
            display: flex;
            gap: 10px;
            width: 100%;
            margin-top: 20px;
        }

        .card-actions button {
            flex: 1;
        }
        
    </style>
</head>
<body>

    <div class="app-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="sidebar-logo">
                    <i class="fas fa-hospital"></i> <span>MediCore</span>
                </div>
            </div>
            <ul class="sidebar-menu">
                <li class="menu-item"><a href="dashboard.jsp" class="menu-link"><i class="fas fa-th-large"></i> <span>Dashboard</span></a></li>
                <li class="menu-item"><a href="patients.jsp" class="menu-link"><i class="fas fa-user-injured"></i> <span>Patients</span></a></li>
                <li class="menu-item"><a href="doctors.jsp" class="menu-link active"><i class="fas fa-user-md"></i> <span>Doctors</span></a></li>
                <li class="menu-item"><a href="appointments.jsp" class="menu-link"><i class="fas fa-calendar-check"></i> <span>Appointments</span></a></li>
                <li class="menu-item"><a href="billing.jsp" class="menu-link"><i class="fas fa-file-invoice-dollar"></i> <span>Billing</span></a></li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-header">
                <div class="header-left">
                    <button id="sidebarToggle" class="btn btn-outline" style="border:none; font-size: 1.2rem;">
                        <i class="fas fa-bars"></i>
                    </button>
                    <h2 style="margin:0; margin-left:15px; font-size: 1.4rem;">Medical Staff</h2>
                </div>
                <div class="header-right" style="display:flex; align-items:center; gap:15px;">
                    <button class="btn btn-primary" onclick="openModal('addDoctorModal')">
                        <i class="fas fa-user-plus"></i> Add Doctor
                    </button>
                    <!-- Notification Dropdown -->
                    <div style="position:relative;">
                        <div style="position:relative; cursor:pointer;" onclick="toggleDropdown('notifDropdown_d')">
                            <i class="fas fa-bell" style="font-size: 1.2rem; color: var(--text-muted);"></i>
                            <span style="position:absolute; top:-5px; right:-5px; background:var(--danger); color:white; font-size:10px; padding:2px 5px; border-radius:50%;">3</span>
                        </div>
                        <div id="notifDropdown_d" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 15px); right:-10px; background:white; min-width:230px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:10px 0;">
                            <div style="padding:0 15px 10px; border-bottom:1px solid #eee; font-weight:600; font-size:0.9rem;">Notifications</div>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">New appointment booked.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">Server backup complete.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--primary); font-size:0.85rem; text-align:center; font-weight:500;">View All</a>
                        </div>
                    </div>
                    <!-- Profile Dropdown -->
                    <div style="position:relative;">
                        <div style="display:flex; align-items:center; gap:8px; cursor:pointer;" onclick="toggleDropdown('profileDropdown_d')">
                            <img src="https://ui-avatars.com/api/?name=Admin+User&background=0D8ABC&color=fff" alt="Admin" style="width:38px; border-radius:50%;">
                            <div>
                                <p style="margin:0; font-weight:600; font-size:0.9rem;">Admin User</p>
                                <p style="margin:0; font-size:0.75rem; color:var(--text-muted);">Administrator <i class="fas fa-chevron-down" style="font-size:0.65rem;"></i></p>
                            </div>
                        </div>
                        <div id="profileDropdown_d" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 10px); right:0; background:white; min-width:180px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:5px 0;">
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-user-circle" style="width:20px; color:var(--primary);"></i> My Profile</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-cog" style="width:20px; color:var(--primary);"></i> Settings</a>
                            <div style="height:1px; background:#eee; margin:5px 0;"></div>
                            <a href="logout.jsp" style="display:block; padding:10px 15px; text-decoration:none; color:var(--danger); font-size:0.9rem;"><i class="fas fa-sign-out-alt" style="width:20px;"></i> Logout</a>
                        </div>
                    </div>
                </div>
            </header>

            <div class="content-body" style="overflow-y: auto;">
                
                <div class="glass-panel" style="margin-bottom: 25px; display:flex; gap: 15px;">
                    <div style="flex: 1; position:relative;">
                        <i class="fas fa-search" style="position:absolute; left:15px; top:12px; color:var(--text-muted)"></i>
                        <input type="text" class="form-control" placeholder="Search by name, specialty..." style="padding-left: 40px;">
                    </div>
                    <select class="form-control" style="width: 250px;">
                        <option>All Specialties</option>
                        <option>Cardiology</option>
                        <option>Neurology</option>
                        <option>Pediatrics</option>
                        <option>Orthopedics</option>
                    </select>
                </div>

                <div class="doctor-grid stagger-container">
                    
                    <%
                        Connection conn = null;
                        PreparedStatement pst = null;
                        ResultSet rs = null;
                        
                        try {
                            conn = DBConnection.getConnection();
                            String sql = "SELECT * FROM doctor ORDER BY doctor_id DESC";
                            pst = conn.prepareStatement(sql);
                            rs = pst.executeQuery();
                            int delay = 1;
                            
                            while(rs.next()) {
                    %>
                    <!-- Generated Card -->
                    <div class="glass-panel doctor-card" style="animation-delay: 0.<%= delay++ %>s;">
                        <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rs.getString("full_name"), "UTF-8") %>&background=random&color=fff&size=150" alt="Doctor" class="doc-profile-img">
                        <h3 class="doc-name"><%= rs.getString("full_name") %></h3>
                        <span class="doc-spec"><%= rs.getString("specialization") %></span>
                        
                        <div class="doc-details">
                            <div class="doc-info-row"><i class="fas fa-envelope"></i> <%= rs.getString("email") %></div>
                            <div class="doc-info-row"><i class="fas fa-phone"></i> <%= rs.getString("phone") %></div>
                            <div class="doc-info-row"><i class="fas fa-clock"></i> <%= rs.getString("availability") %></div>
                            <div class="doc-info-row"><i class="fas fa-money-bill-wave"></i> $<%= rs.getString("consultation_fee") %> / session</div>
                        </div>
                        
                        <div class="card-actions">
                            <button type="button" class="btn btn-outline" style="padding: 5px; flex:1;" onclick="openEditModal('<%= rs.getString("doctor_id") %>', '<%= rs.getString("full_name") %>', '<%= rs.getString("specialization") %>', '<%= rs.getString("email") %>', '<%= rs.getString("phone") %>', '<%= rs.getString("availability") %>', '<%= rs.getString("consultation_fee") %>')"><i class="fas fa-edit"></i> Edit</button>
                            <form action="doctorController" method="POST" style="flex:1; margin:0;">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="doctor_id" value="<%= rs.getString("doctor_id") %>">
                                <input type="hidden" name="username" value="<%= rs.getString("username") %>">
                                <button type="submit" class="btn btn-danger" style="padding: 5px; width:100%; height:100%; background: #dc3545; border-color: #dc3545; color: white;" onclick="return confirm('Are you sure you want to permanently delete this doctor?');"><i class="fas fa-trash"></i> Delete</button>
                            </form>
                        </div>
                    </div>
                    <%
                            }
                        } catch(Exception e) {
                            e.printStackTrace();
                        } finally {
                            if(rs!=null) rs.close();
                            if(pst!=null) pst.close();
                            if(conn!=null) conn.close();
                        }
                    %>

                    <!-- Add New Card placeholder -->
                    <div class="glass-panel doctor-card" style="animation-delay: 0.3s; justify-content: center; border: 2px dashed rgba(0, 123, 255, 0.4); background: rgba(0, 123, 255, 0.02); cursor: pointer;" onclick="openModal('addDoctorModal')">
                        <div style="width: 80px; height: 80px; border-radius: 50%; background: rgba(0, 123, 255, 0.1); display: flex; align-items: center; justify-content: center; color: var(--primary); font-size: 2rem; margin-bottom: 15px;">
                            <i class="fas fa-plus"></i>
                        </div>
                        <h3 style="color: var(--primary);">Add New Doctor</h3>
                        <p style="color: var(--text-muted); font-size: 0.9rem;">Click to register a new staff member</p>
                    </div>

                </div>

            </div>
        </main>
    </div>

    <!-- Add Doctor Modal -->
    <div class="modal-overlay" id="addDoctorModal">
        <div class="modal-content">
            <h3 style="margin-top:0;">Register Doctor</h3>
            <p class="login-subtitle" style="margin-bottom: 20px;">Enter staff credentials to create a record.</p>
            
            <form id="addDoctorForm" action="doctorController" method="POST">
                <input type="hidden" name="action" value="add">
                
                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Full Name</label>
                        <input type="text" name="full_name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Specialization</label>
                        <input type="text" name="specialization" class="form-control" placeholder="e.g. Cardiology" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Username</label>
                        <input type="text" name="username" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Fee ($)</label>
                        <input type="number" step="0.01" name="fee" class="form-control" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Email</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Phone</label>
                        <input type="text" name="phone" class="form-control" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Availability</label>
                    <input type="text" name="availability" class="form-control" placeholder="e.g. 10 AM - 4 PM" required>
                </div>

                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
                    <button type="button" class="btn btn-outline" onclick="closeModal('addDoctorModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary" id="saveDoctorBtn">Submit Profile</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Doctor Modal -->
    <div class="modal-overlay" id="editDoctorModal">
        <div class="modal-content">
            <h3 style="margin-top:0;">Edit Doctor Profile</h3>
            <p class="login-subtitle" style="margin-bottom: 20px;">Update staff information.</p>
            
            <form id="editDoctorForm" action="doctorController" method="POST">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="doctor_id" id="edit_doctor_id">
                
                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Full Name</label>
                        <input type="text" name="full_name" id="edit_full_name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Specialization</label>
                        <input type="text" name="specialization" id="edit_specialization" class="form-control" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Email</label>
                        <input type="email" name="email" id="edit_email" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Fee ($)</label>
                        <input type="number" step="0.01" name="fee" id="edit_fee" class="form-control" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Phone</label>
                        <input type="text" name="phone" id="edit_phone" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Availability</label>
                        <input type="text" name="availability" id="edit_availability" class="form-control" required>
                    </div>
                </div>

                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
                    <button type="button" class="btn btn-outline" onclick="closeModal('editDoctorModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Save Changes</button>
                </div>
            </form>
        </div>
    </div>

    <script src="js/app.js"></script>
    <script>
        function openEditModal(id, name, spec, email, phone, avail, fee) {
            document.getElementById('edit_doctor_id').value = id;
            document.getElementById('edit_full_name').value = name;
            document.getElementById('edit_specialization').value = spec;
            document.getElementById('edit_email').value = email;
            document.getElementById('edit_phone').value = phone;
            document.getElementById('edit_availability').value = avail;
            document.getElementById('edit_fee').value = fee;
            openModal('editDoctorModal');
        }
    </script>
</body>
</html>
