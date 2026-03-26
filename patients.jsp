<%@ page import="java.sql.*, utils.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Patient Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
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
                <li class="menu-item"><a href="patients.jsp" class="menu-link active"><i class="fas fa-user-injured"></i> <span>Patients</span></a></li>
                <li class="menu-item"><a href="doctors.jsp" class="menu-link"><i class="fas fa-user-md"></i> <span>Doctors</span></a></li>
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
                    <h2 style="margin:0; margin-left:15px; font-size: 1.4rem;">Patient Directory</h2>
                </div>
                <div class="header-right" style="display:flex; align-items:center; gap:15px;">
                    <button class="btn btn-primary" onclick="openModal('addPatientModal')">
                        <i class="fas fa-plus"></i> Add New Patient
                    </button>
                    <!-- Notification Dropdown -->
                    <div style="position:relative;">
                        <div style="position:relative; cursor:pointer;" onclick="toggleDropdown('notifDropdown_p')">
                            <i class="fas fa-bell" style="font-size: 1.2rem; color: var(--text-muted);"></i>
                            <span style="position:absolute; top:-5px; right:-5px; background:var(--danger); color:white; font-size:10px; padding:2px 5px; border-radius:50%;">3</span>
                        </div>
                        <div id="notifDropdown_p" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 15px); right:-10px; background:white; min-width:230px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:10px 0;">
                            <div style="padding:0 15px 10px; border-bottom:1px solid #eee; font-weight:600; font-size:0.9rem;">Notifications</div>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">New appointment booked.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">Server backup complete.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--primary); font-size:0.85rem; text-align:center; font-weight:500;">View All</a>
                        </div>
                    </div>
                    <!-- Profile Dropdown -->
                    <div style="position:relative;">
                        <div style="display:flex; align-items:center; gap:8px; cursor:pointer;" onclick="toggleDropdown('profileDropdown_p')">
                            <img src="https://ui-avatars.com/api/?name=Admin+User&background=0D8ABC&color=fff" alt="Admin" style="width:38px; border-radius:50%;">
                            <div>
                                <p style="margin:0; font-weight:600; font-size:0.9rem;">Admin User</p>
                                <p style="margin:0; font-size:0.75rem; color:var(--text-muted);">Administrator <i class="fas fa-chevron-down" style="font-size:0.65rem;"></i></p>
                            </div>
                        </div>
                        <div id="profileDropdown_p" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 10px); right:0; background:white; min-width:180px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:5px 0;">
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-user-circle" style="width:20px; color:var(--primary);"></i> My Profile</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-cog" style="width:20px; color:var(--primary);"></i> Settings</a>
                            <div style="height:1px; background:#eee; margin:5px 0;"></div>
                            <a href="logout.jsp" style="display:block; padding:10px 15px; text-decoration:none; color:var(--danger); font-size:0.9rem;"><i class="fas fa-sign-out-alt" style="width:20px;"></i> Logout</a>
                        </div>
                    </div>
                </div>
            </header>

            <div class="content-body stagger-container" style="overflow-y: auto;">
                
                <div class="glass-panel" style="margin-bottom: 20px; display:flex; justify-content:space-between; align-items:center;">
                    <div style="position:relative; width: 300px;">
                        <i class="fas fa-search" style="position:absolute; left:15px; top:12px; color:var(--text-muted)"></i>
                        <input type="text" class="form-control" placeholder="Search patients..." style="padding-left: 40px;">
                    </div>
                    <div>
                        <button class="btn btn-outline"><i class="fas fa-filter"></i> Filter</button>
                        <button class="btn btn-outline"><i class="fas fa-file-export"></i> Export</button>
                    </div>
                </div>

                <div class="table-responsive animate-slide-up" style="animation-delay: 0.2s;">
                    <table class="modern-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Patient Name</th>
                                <th>Gender</th>
                                <th>Blood Group</th>
                                <th>Phone</th>
                                <th>Registered</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="patientTableBody">
                            <% 
                                Connection conn = null;
                                PreparedStatement pst = null;
                                ResultSet rs = null;
                                try {
                                    conn = DBConnection.getConnection();
                                    String sql = "SELECT * FROM patient ORDER BY created_at DESC";
                                    pst = conn.prepareStatement(sql);
                                    rs = pst.executeQuery();
                                    
                                    while(rs.next()) {
                            %>
                            <tr>
                                <td>#P00<%= rs.getInt("patient_id") %></td>
                                <td><div style="display:flex; align-items:center; gap:10px;">
                                        <img src="https://ui-avatars.com/api/?name=<%= java.net.URLEncoder.encode(rs.getString("full_name"), "UTF-8") %>&background=random" style="width:30px; border-radius:50%;">
                                        <strong><%= rs.getString("full_name") %></strong>
                                    </div>
                                </td>
                                <td><%= rs.getString("gender") %></td>
                                <td><span class="badge badge-warning"><%= rs.getString("blood_group") %></span></td>
                                <td><%= rs.getString("phone") %></td>
                                <td><%= rs.getDate("created_at") %></td>
                                <td style="display:flex; gap:5px;">
                                    <button type="button" class="btn btn-outline" style="padding: 5px 10px; border:none; color:var(--primary)" onclick="openEditModal('<%= rs.getString("patient_id") %>', '<%= rs.getString("full_name") %>', '<%= rs.getString("dob") %>', '<%= rs.getString("gender") %>', '<%= rs.getString("email") %>', '<%= rs.getString("phone") %>')"><i class="fas fa-edit"></i></button>
                                    <form action="patientController" method="POST" style="margin:0;">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="patient_id" value="<%= rs.getString("patient_id") %>">
                                        <input type="hidden" name="username" value="<%= rs.getString("username") %>">
                                        <button type="submit" class="btn btn-outline" style="padding: 5px 10px; border:none; color:var(--danger)" onclick="return confirm('Are you sure you want to completely delete <%= rs.getString("full_name") %>?');"><i class="fas fa-trash"></i></button>
                                    </form>
                                </td>
                            </tr>
                            <% 
                                    }
                                } catch(Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    if(rs != null) rs.close();
                                    if(pst != null) pst.close();
                                    if(conn != null) conn.close();
                                }
                            %>
                        </tbody>
                    </table>
                </div>
                
                <!-- Pagination -->
                <div style="display:flex; justify-content:flex-end; margin-top: 20px;" class="animate-slide-up" style="animation-delay: 0.3s;">
                    <button class="btn btn-outline" style="border-radius: 4px 0 0 4px; padding: 5px 15px;">Prev</button>
                    <button class="btn btn-primary" style="border-radius: 0; padding: 5px 15px;">1</button>
                    <button class="btn btn-outline" style="border-radius: 0; padding: 5px 15px;">2</button>
                    <button class="btn btn-outline" style="border-radius: 0 4px 4px 0; padding: 5px 15px;">Next</button>
                </div>

            </div>
        </main>
    </div>

    <!-- Add Patient Modal -->
    <div class="modal-overlay" id="addPatientModal">
        <div class="modal-content">
            <h3 style="margin-top:0;">Register New Patient</h3>
            <p class="login-subtitle" style="margin-bottom: 20px;">Enter patient details to create a record.</p>
            
            <form id="addPatientForm" action="patientController" method="POST">
                <input type="hidden" name="action" value="add">
                
                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Full Name</label>
                        <input type="text" name="full_name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Username</label>
                        <input type="text" name="username" class="form-control" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Date of Birth</label>
                        <input type="date" name="dob" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Gender</label>
                        <select name="gender" class="form-control" required>
                            <option value="">Select Gender</option>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                            <option value="Other">Other</option>
                        </select>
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

                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
                    <button type="button" class="btn btn-outline" onclick="closeModal('addPatientModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary" id="savePatientBtn">Save Patient</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Patient Modal -->
    <div class="modal-overlay" id="editPatientModal">
        <div class="modal-content">
            <h3 style="margin-top:0;">Edit Patient Profile</h3>
            <p class="login-subtitle" style="margin-bottom: 20px;">Update patient information.</p>
            
            <form id="editPatientForm" action="patientController" method="POST">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="patient_id" id="edit_patient_id">
                
                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Full Name</label>
                        <input type="text" name="full_name" id="edit_full_name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Date of Birth</label>
                        <input type="date" name="dob" id="edit_dob" class="form-control" required>
                    </div>
                </div>

                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label class="form-label">Gender</label>
                        <select name="gender" id="edit_gender" class="form-control" required>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Email</label>
                        <input type="email" name="email" id="edit_email" class="form-control" required>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Phone</label>
                    <input type="text" name="phone" id="edit_phone" class="form-control" required>
                </div>

                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:20px;">
                    <button type="button" class="btn btn-outline" onclick="closeModal('editPatientModal')">Cancel</button>
                    <button type="submit" class="btn btn-primary">Save Changes</button>
                </div>
            </form>
        </div>
    </div>

    <script src="js/app.js"></script>
    <script>
        function openEditModal(id, name, dob, gender, email, phone) {
            document.getElementById('edit_patient_id').value = id;
            document.getElementById('edit_full_name').value = name;
            document.getElementById('edit_dob').value = dob;
            document.getElementById('edit_gender').value = gender;
            document.getElementById('edit_email').value = email;
            document.getElementById('edit_phone').value = phone;
            openModal('editPatientModal');
        }
    </script>
</body>
</html>
