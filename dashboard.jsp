<%@ page import="java.sql.*, utils.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HMS | Admin Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    <!-- Chart.js for animated charts -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .stat-card {
            display: flex;
            align-items: center;
            padding: 1.5rem;
            gap: 20px;
        }
        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
        }
        .bg-blue-light { background: rgba(0, 123, 255, 0.1); color: var(--primary); }
        .bg-teal-light { background: rgba(32, 201, 151, 0.1); color: var(--secondary); }
        .bg-orange-light { background: rgba(253, 126, 20, 0.1); color: #fd7e14; }
        .bg-purple-light { background: rgba(111, 66, 193, 0.1); color: #6f42c1; }

        .stat-content h3 {
            font-size: 1.8rem;
            margin: 0;
            color: var(--text-main);
        }
        .stat-content p {
            color: var(--text-muted);
            margin: 0;
            font-size: 0.9rem;
            font-weight: 500;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .charts-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }

        @media (max-width: 992px) {
            .charts-grid {
                grid-template-columns: 1fr;
            }
        }
        
        .notification-list {
            list-style: none;
            padding: 0;
        }
        
        .notification-item {
            padding: 12px 0;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: flex-start;
            gap: 15px;
            transition: var(--transition);
        }
        
        .notification-item:hover {
            background: rgba(0,0,0,0.02);
            padding-left: 5px;
        }
        
        .notification-icon {
            width: 35px;
            height: 35px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
            flex-shrink: 0;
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
                <li class="menu-item">
                    <a href="dashboard.jsp" class="menu-link active">
                        <i class="fas fa-th-large"></i> <span>Dashboard</span>
                    </a>
                </li>
                <li class="menu-item">
                    <a href="patients.jsp" class="menu-link">
                        <i class="fas fa-user-injured"></i> <span>Patients</span>
                    </a>
                </li>
                <li class="menu-item">
                    <a href="doctors.jsp" class="menu-link">
                        <i class="fas fa-user-md"></i> <span>Doctors</span>
                    </a>
                </li>
                <li class="menu-item">
                    <a href="appointments.jsp" class="menu-link">
                        <i class="fas fa-calendar-check"></i> <span>Appointments</span>
                    </a>
                </li>
                <li class="menu-item">
                    <a href="billing.jsp" class="menu-link">
                        <i class="fas fa-file-invoice-dollar"></i> <span>Billing</span>
                    </a>
                </li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Top Header -->
            <header class="top-header">
                <div class="header-left">
                    <button id="sidebarToggle" class="btn btn-outline" style="border:none; font-size: 1.2rem;">
                        <i class="fas fa-bars"></i>
                    </button>
                    <h2 style="margin:0; display:inline-block; margin-left:15px; font-size: 1.4rem;">Admin Overview</h2>
                </div>
                <div class="header-right" style="display:flex; align-items:center; gap:20px;">
                    <!-- Notification Dropdown -->
                    <div style="position:relative;">
                        <div style="position:relative; cursor:pointer;" onclick="toggleDropdown('notifDropdown_dash')">
                            <i class="fas fa-bell" style="font-size: 1.2rem; color: var(--text-muted);"></i>
                            <span style="position:absolute; top:-5px; right:-5px; background:var(--danger); color:white; font-size:10px; padding:2px 5px; border-radius:50%;">3</span>
                        </div>
                        <div id="notifDropdown_dash" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 15px); right:-10px; background:white; min-width:250px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:10px 0;">
                            <div style="padding:0 15px 10px; border-bottom:1px solid #eee; font-weight:600; font-size:0.9rem;">Notifications</div>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">New appointment booked.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.85rem; border-bottom:1px solid #f5f5f5;">Server backup complete.</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--primary); font-size:0.85rem; text-align:center; font-weight:500;">View All</a>
                        </div>
                    </div>
                    
                    <!-- Profile Dropdown -->
                    <div style="position:relative;">
                        <div style="display:flex; align-items:center; gap:10px; cursor: pointer;" onclick="toggleDropdown('profileDropdown_dash')">
                            <img src="https://ui-avatars.com/api/?name=Admin+User&background=0D8ABC&color=fff" alt="Admin" style="width:40px; border-radius:50%;">
                            <div>
                                <p style="margin:0; font-weight:600; font-size:0.9rem;">Admin User</p>
                                <p style="margin:0; font-size:0.75rem; color:var(--text-muted);">Administrator <i class="fas fa-chevron-down" style="font-size:0.7rem; margin-left:3px;"></i></p>
                            </div>
                        </div>
                        <div id="profileDropdown_dash" class="admin-dropdown" style="display:none; position:absolute; top:calc(100% + 10px); right:0; background:white; min-width:180px; box-shadow:0 10px 25px rgba(0,0,0,0.1); border-radius:8px; z-index:1000; padding:5px 0;">
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-user-circle" style="width:20px; color:var(--primary);"></i> My Profile</a>
                            <a href="#" style="display:block; padding:10px 15px; text-decoration:none; color:var(--text-main); font-size:0.9rem;"><i class="fas fa-cog" style="width:20px; color:var(--primary);"></i> Settings</a>
                            <div style="height:1px; background:#eee; margin:5px 0;"></div>
                            <a href="logout.jsp" style="display:block; padding:10px 15px; text-decoration:none; color:var(--danger); font-size:0.9rem;"><i class="fas fa-sign-out-alt" style="width:20px;"></i> Logout</a>
                        </div>
                    </div>
                </div>
            </header>

            <!-- Dashboard Body -->
            <div class="content-body" style="overflow-y: auto;">
                
                <!-- AI Generated Hero Banner -->
                <img src="img/admin_banner_1774160490632.png" alt="Admin Dashboard" style="width: 100%; height: 250px; object-fit: cover; border-radius: var(--border-radius); box-shadow: var(--shadow-soft); margin-bottom: 25px; animation: fadeIn 0.8s ease-out;">

                <!-- Dashboard Stats -->
                <% 
                    int totalPatients = 0;
                    int totalDoctors = 0;
                    int todayAppointments = 0;
                    double monthlyRevenue = 0.0;
                    
                    Connection conn = null;
                    Statement stmt = null;
                    ResultSet rs = null;
                    
                    try {
                        conn = DBConnection.getConnection();
                        stmt = conn.createStatement();
                        
                        rs = stmt.executeQuery("SELECT count(*) FROM patient");
                        if(rs.next()) totalPatients = rs.getInt(1);
                        rs.close();
                        
                        rs = stmt.executeQuery("SELECT count(*) FROM doctor");
                        if(rs.next()) totalDoctors = rs.getInt(1);
                        rs.close();
                        
                        rs = stmt.executeQuery("SELECT count(*) FROM appointment WHERE appointment_date = CURDATE()");
                        if(rs.next()) todayAppointments = rs.getInt(1);
                        rs.close();
                        
                        // Placeholder for monthly revenue if no 'bill_date' column, using a simple sum
                        rs = stmt.executeQuery("SELECT COALESCE(SUM(total_amount), 0) FROM bill");
                        if(rs.next()) monthlyRevenue = rs.getDouble(1);
                        
                    } catch(Exception e) { e.printStackTrace(); } 
                    finally {
                        if(rs != null) rs.close();
                        if(stmt != null) stmt.close();
                        if(conn != null) conn.close();
                    }
                %>
                <!-- KPI Cards (Staggered Entrance) -->
                <div class="dashboard-grid stagger-container">
                    <div class="glass-panel stat-card">
                        <div class="stat-icon bg-blue-light">
                            <i class="fas fa-procedures"></i>
                        </div>
                        <div class="stat-content">
                            <h3 class="counter-anim" data-target="<%= totalPatients %>">0</h3>
                            <p>Total Patients</p>
                        </div>
                    </div>
                    
                    <div class="glass-panel stat-card">
                        <div class="stat-icon bg-teal-light">
                            <i class="fas fa-user-md"></i>
                        </div>
                        <div class="stat-content">
                            <h3 class="counter-anim" data-target="<%= totalDoctors %>">0</h3>
                            <p>Available Doctors</p>
                        </div>
                    </div>
                    
                    <div class="glass-panel stat-card">
                        <div class="stat-icon bg-orange-light">
                            <i class="fas fa-calendar-alt"></i>
                        </div>
                        <div class="stat-content">
                            <h3 class="counter-anim" data-target="<%= todayAppointments %>">0</h3>
                            <p>Appointments Today</p>
                        </div>
                    </div>
                    
                    <div class="glass-panel stat-card">
                        <div class="stat-icon bg-purple-light">
                            <i class="fas fa-wallet"></i>
                        </div>
                        <div class="stat-content">
                            <h3>$<span class="counter-anim" data-target="<%= (int)monthlyRevenue %>">0</span></h3>
                            <p>Monthly Revenue</p>
                        </div>
                    </div>
                </div>

                <!-- Charts Section -->
                <div class="charts-grid stagger-container">
                    <!-- Main Area Chart -->
                    <div class="glass-panel" style="animation-delay: 0.4s">
                        <h4 style="margin-bottom: 20px;">Patient Influx (Last 6 Months)</h4>
                        <canvas id="patientChart" height="100"></canvas>
                    </div>

                    <!-- Side Notifications list -->
                    <div class="glass-panel" style="animation-delay: 0.5s">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 20px;">
                            <h4 style="margin:0;">Live Updates</h4>
                            <span class="badge badge-success">Live</span>
                        </div>
                        <ul class="notification-list">
                            <li class="notification-item animate-slide-up" style="animation-delay: 0.6s">
                                <div class="notification-icon bg-blue-light"><i class="fas fa-calendar-check"></i></div>
                                <div>
                                    <p style="margin:0; font-size:0.9rem; font-weight:500;">New Appointment</p>
                                    <p style="margin:0; font-size:0.8rem; color:var(--text-muted);">John Doe booked Dr. Smith</p>
                                    <span style="font-size:0.75rem; color:#aaa;">2 min ago</span>
                                </div>
                            </li>
                            <li class="notification-item animate-slide-up" style="animation-delay: 0.7s">
                                <div class="notification-icon bg-teal-light"><i class="fas fa-check-circle"></i></div>
                                <div>
                                    <p style="margin:0; font-size:0.9rem; font-weight:500;">Payment Received</p>
                                    <p style="margin:0; font-size:0.8rem; color:var(--text-muted);">Invoice #8934 paid via Stripe</p>
                                    <span style="font-size:0.75rem; color:#aaa;">15 min ago</span>
                                </div>
                            </li>
                            <li class="notification-item animate-slide-up" style="animation-delay: 0.8s">
                                <div class="notification-icon bg-orange-light"><i class="fas fa-user-plus"></i></div>
                                <div>
                                    <p style="margin:0; font-size:0.9rem; font-weight:500;">New Patient Registered</p>
                                    <p style="margin:0; font-size:0.8rem; color:var(--text-muted);">Sarah Connor just joined</p>
                                    <span style="font-size:0.75rem; color:#aaa;">1 hr ago</span>
                                </div>
                            </li>
                        </ul>
                        <button class="btn btn-outline" style="width:100%; margin-top:15px; padding:8px;">View All</button>
                    </div>
                </div>

            </div>
        </main>
    </div>

    <script src="js/app.js"></script>
    <script>
        // Init Chart.js with animations
        document.addEventListener('DOMContentLoaded', function() {
            const ctx = document.getElementById('patientChart').getContext('2d');
            
            // Gradient for chart
            let gradientFill = ctx.createLinearGradient(0, 0, 0, 400);
            gradientFill.addColorStop(0, "rgba(0, 123, 255, 0.5)");
            gradientFill.addColorStop(1, "rgba(0, 123, 255, 0.05)");

            new Chart(ctx, {
                type: 'line',
                data: {
                    labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
                    datasets: [{
                        label: 'New Patients',
                        data: [65, 85, 70, 120, 90, 150],
                        backgroundColor: gradientFill,
                        borderColor: '#007bff',
                        borderWidth: 3,
                        pointBackgroundColor: '#ffffff',
                        pointBorderColor: '#007bff',
                        pointBorderWidth: 2,
                        pointRadius: 4,
                        pointHoverRadius: 6,
                        fill: true,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: { display: false }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                borderDash: [5, 5],
                                color: 'rgba(0,0,0,0.05)',
                                drawBorder: false
                            }
                        },
                        x: {
                            grid: { display: false }
                        }
                    },
                    animation: {
                        y: {
                            duration: 2000,
                            easing: 'easeOutBounce'
                        }
                    }
                }
            });

            // Demo toast notification
            setTimeout(() => {
                showToast("System diagnostic completed successfully.");
            }, 1000);
        });
    </script>
</body>
</html>
