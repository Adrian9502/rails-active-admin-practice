# Understanding the Complete Data Flow

1. User submits form
   ↓
2. Rails receives params:
   {
   customer_id: 1,
   status: "pending",
   order_items_attributes: [
   { product_id: 1, quantity: 2 }
   ]
   }
   ↓
3. Order.create starts
   ↓
4. before_validation runs → generates order_number
   ↓
5. Order saved to database
   ↓
6. accepts_nested_attributes_for processes order_items_attributes
   ↓
7. OrderItem.create starts for each item
   ↓
8. before_validation runs → sets price from product
   ↓
9. OrderItem saved
   ↓
10. after_save runs → calls order.calculate_total
    ↓
11. Order total updated
    ↓
12. Done! Order created with items and correct total
