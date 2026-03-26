<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Registration | MediCore HMS</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/style.css">
    
    <style>
        body { margin: 0; padding: 0; min-height: 100vh; display: flex; font-family: 'Inter', sans-serif; background: #ffffff; }
        .split-left {
            flex: 1;
            background-image: url('img/register_banner_1774160543628.png');
            background-size: cover;
            background-position: center;
            position: relative;
            display: flex; align-items: center; justify-content: center; color: white;
        }
        .split-left::before {
            content: ''; position: absolute; top:0; left:0; right:0; bottom:0;
            background: linear-gradient(135deg, rgba(30, 58, 138, 0.8) 0%, rgba(15, 23, 42, 0.9) 100%);
        }
        .split-content { position: relative; z-index: 2; text-align: center; padding: 2rem; }
        
        .split-right {
            flex: 1.2;
            display: flex; align-items: center; justify-content: center;
            padding: 3rem; background: #f8fafc; overflow-y: auto;
        }
        .reg-container {
            width: 100%; max-width: 600px;
            background: white; padding: 2.5rem; border-radius: 16px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.05);
            animation: slideUp 0.6s ease-out forwards;
        }
        @media (max-width: 900px) { .split-left { display: none; } }
    </style>
</head>
<body>

    <div class="split-left">
        <div class="split-content">
            <i class="fas fa-file-medical-alt" style="font-size: 4rem; color: #38bdf8; margin-bottom: 20px;"></i>
            <h1 style="font-size: 2.5rem; font-weight: 800; margin-bottom: 15px;">Join MediCore</h1>
            <p style="font-size: 1.1rem; opacity: 0.9; max-width: 400px; margin: 0 auto;">Register today to manage your appointments, view test results, and communicate securely with your doctors.</p>
        </div>
    </div>

    <div class="split-right">
        <div class="reg-container">
            <div style="text-align: center; margin-bottom: 2rem;">
                <h2 style="font-size: 1.8rem; font-weight: 700; color: #0f172a;">Patient Sign Up</h2>
                <p style="color: #64748b;">Create your secure patient portal account</p>
            </div>
            
            <% if ("error".equals(request.getParameter("status"))) { %>
                <div style="background: #fef2f2; color: #b91c1c; padding: 12px; border-left: 4px solid #ef4444; margin-bottom: 20px; border-radius: 4px;">
                    <i class="fas fa-exclamation-circle"></i> Registration failed. Username may already exist.
                </div>
            <% } %>

            <form action="registerPatient" method="POST">
                
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 15px;">
                    <div>
                        <label class="form-label">Full Name</label>
                        <input type="text" name="full_name" class="form-control" style="padding-left:15px;" required>
                    </div>
                    <div>
                        <label class="form-label">Email Address</label>
                        <input type="email" name="email" class="form-control" style="padding-left:15px;" required>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 15px; margin-bottom: 15px;">
                    <div>
                        <label class="form-label">Phone Number</label>
                        <input type="text" name="phone" class="form-control" style="padding-left:15px;" required>
                    </div>
                    <div>
                        <label class="form-label">Date of Birth</label>
                        <input type="date" name="dob" class="form-control" style="padding-left:15px;" required>
                    </div>
                    <div>
                        <label class="form-label">Gender</label>
                        <select name="gender" class="form-control" style="padding-left:15px; appearance:auto;" required>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                </div>

                <hr style="border: 0; border-top: 1px solid #e2e8f0; margin: 25px 0;">

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 25px;">
                    <div>
                        <label class="form-label">Choose a Username</label>
                        <input type="text" name="username" class="form-control" style="padding-left:15px;" required>
                    </div>
                    <div>
                        <label class="form-label">Create Password</label>
                        <input type="password" name="password" class="form-control" style="padding-left:15px;" required>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; height: 50px; font-size: 1.1rem; font-weight: 600;">
                    Complete Registration <i class="fas fa-arrow-right" style="margin-left: 10px;"></i>
                </button>
                
                <div style="text-align: center; margin-top: 20px;">
                    <span style="color: #64748b;">Already have an account?</span> 
                    <a href="index.html" style="font-weight: 600; color: var(--primary);">Sign In here</a>
                </div>
            </form>
        </div>
    </div>

</body>
</html>
