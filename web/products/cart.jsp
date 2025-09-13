<%-- 
    Document   : cart.jsp
    Created on : 11 Sept 2025
    Author     : manas
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,db.dbConnection" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shopping Cart - E-Commerce</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', sans-serif;
            background: #f8fafc;
            color: #1f2937;
        }
        
        .header {
            background: linear-gradient(135deg, #8b5cf6 0%, #6366f1 100%);
            color: white;
            padding: 20px 0;
            text-align: center;
        }
        
        .container {
            max-width: 1000px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .cart-item {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            display: flex;
            align-items: center;
            gap: 20px;
        }
        
        .item-image {
            width: 80px;
            height: 80px;
            background: #e5e7eb;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }
        
        .item-details {
            flex: 1;
        }
        
        .item-name {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 5px;
        }
        
        .item-price {
            font-size: 16px;
            color: #059669;
            font-weight: 600;
        }
        
        .quantity-controls {
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 10px 0;
        }
        
        .qty-btn {
            background: #e5e7eb;
            border: none;
            width: 30px;
            height: 30px;
            border-radius: 50%;
            cursor: pointer;
            font-weight: 600;
        }
        
        .qty-btn:hover {
            background: #d1d5db;
        }
        
        .remove-btn {
            background: #ef4444;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 12px;
        }
        
        .cart-summary {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            margin-top: 20px;
        }
        
        .total-price {
            font-size: 24px;
            font-weight: 700;
            color: #1f2937;
            text-align: right;
            margin-bottom: 20px;
        }
        
        .checkout-btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #8b5cf6 0%, #6366f1 100%);
            color: white;
            border: none;
            border-radius: 30px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .checkout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(139, 92, 246, 0.4);
        }
        
        .empty-cart {
            text-align: center;
            padding: 50px;
            color: #6b7280;
        }
        
        .back-link {
            color: #8b5cf6;
            text-decoration: none;
            font-weight: 500;
            margin-bottom: 20px;
            display: inline-block;
        }
        
        .back-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Shopping Cart</h1>
        <p>Review your selected items</p>
    </div>
    
    <div class="container">
        <a href="index.jsp" class="back-link">← Continue Shopping</a>
        
        <%
            // Handle cart actions
            String action = request.getParameter("action");
            String cartIdStr = request.getParameter("cart_id");
            
            if ("remove".equals(action) && cartIdStr != null) {
                try {
                    int cartId = Integer.parseInt(cartIdStr);
                    Connection conn = db.dbConnection.getConnection();
                    
                    String deleteSql = "DELETE FROM cart WHERE cart_id = ?";
                    PreparedStatement ps = conn.prepareStatement(deleteSql);
                    ps.setInt(1, cartId);
                    ps.executeUpdate();
                    
                    ps.close();
                    conn.close();
                } catch (Exception e) {
                    out.println("<p style='color:red;'>Error removing item: " + e.getMessage() + "</p>");
                }
            }
            
            // Display cart items
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            double totalAmount = 0;
            int itemCount = 0;
            
            try {
                conn = db.dbConnection.getConnection();
                String sql = "SELECT c.cart_id, c.quantity, p.product_name, p.price, p.category " +
                            "FROM cart c JOIN products p ON c.product_id = p.product_id " +
                            "WHERE c.user_id = 1 ORDER BY c.added_at DESC";
                ps = conn.prepareStatement(sql);
                rs = ps.executeQuery();
                
                while (rs.next()) {
                    int cartId = rs.getInt("cart_id");
                    int quantity = rs.getInt("quantity");
                    String productName = rs.getString("product_name");
                    double price = rs.getDouble("price");
                    String category = rs.getString("category");
                    double itemTotal = price * quantity;
                    totalAmount += itemTotal;
                    itemCount++;
                    
                    // Choose emoji based on category
                    String emoji = "📦";
                    if ("Electronics".equals(category)) emoji = "📱";
                    else if ("Fashion".equals(category)) emoji = "👕";
                    else if ("Books".equals(category)) emoji = "📚";
                    else if ("HomeGarden".equals(category)) emoji = "🏠";
                    else if ("SportsFitness".equals(category)) emoji = "🏃‍♂️";
                    else if ("ToysGame".equals(category)) emoji = "🎮";
        %>
                    <div class="cart-item">
                        <div class="item-image">
                            <%= emoji %>
                        </div>
                        <div class="item-details">
                            <div class="item-name"><%= productName %></div>
                            <div class="item-price">$<%= String.format("%.2f", price) %> each</div>
                            <div class="quantity-controls">
                                <span>Quantity: <%= quantity %></span>
                                <span style="margin-left: 20px; font-weight: 600;">
                                    Subtotal: $<%= String.format("%.2f", itemTotal) %>
                                </span>
                            </div>
                        </div>
                        <form method="post" style="margin: 0;">
                            <input type="hidden" name="action" value="remove">
                            <input type="hidden" name="cart_id" value="<%= cartId %>">
                            <button type="submit" class="remove-btn">Remove</button>
                        </form>
                    </div>
        <%
                }
                
                if (itemCount == 0) {
        %>
                    <div class="empty-cart">
                        <h2>Your cart is empty</h2>
                        <p>Start shopping to add items to your cart!</p>
                        <a href="index.jsp" style="color: #8b5cf6; text-decoration: none; font-weight: 600;">
                            Browse Products →
                        </a>
                    </div>
        <%
                } else {
        %>
                    <div class="cart-summary">
                        <div class="total-price">
                            Total: $<%= String.format("%.2f", totalAmount) %>
                        </div>
                        <button class="checkout-btn" onclick="alert('Checkout functionality coming soon!')">
                            Proceed to Checkout (<%= itemCount %> items)
                        </button>
                    </div>
        <%
                }
                
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading cart: " + e.getMessage() + "</p>");
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception ex) {}
                try { if (ps != null) ps.close(); } catch (Exception ex) {}
                try { if (conn != null) conn.close(); } catch (Exception ex) {}
            }
        %>
    </div>
</body>
</html>
