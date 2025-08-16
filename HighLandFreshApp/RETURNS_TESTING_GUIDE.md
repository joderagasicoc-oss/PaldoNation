# Highland Fresh Returns Feature - Testing Guide

## 🧪 Testing the Returns Feature

### Prerequisites
1. ✅ Database with existing sales transactions
2. ✅ User with Cashier or Admin role
3. ✅ Web server running (XAMPP)

### Test Scenarios

#### 1. Access Returns Page
- **URL**: `http://localhost/HighLandFreshApp/html/returns.html`
- **Expected**: Returns page loads with Highland Fresh branding
- **Features to Test**:
  - ✅ Receipt lookup form
  - ✅ Quick action cards
  - ✅ Return history section
  - ✅ Keyboard shortcuts (F1, F2)

#### 2. Receipt Lookup
- **Action**: Enter existing receipt number (e.g., `SALE20250001`)
- **Expected**: Sale details appear with returnable items
- **Test Cases**:
  - Valid receipt number → Sale details shown
  - Invalid receipt number → Error message
  - Empty input → Validation error
  - Barcode scanning simulation → Auto-submit

#### 3. Return Item Selection
- **Action**: Check items for return
- **Expected**: Return options appear (quantity, condition, restock)
- **Test Cases**:
  - Select items → Enable quantity input
  - Change quantity → Update return total
  - Select condition → Update restock eligibility
  - Deselect items → Hide options, reset totals

#### 4. Return Processing
- **Action**: Click "Process Return" button
- **Expected**: Return submitted to API
- **Test Cases**:
  - Valid return → Success message and return number
  - Missing reason → Validation error
  - Zero quantity → Validation error
  - Exceed available quantity → Error message

#### 5. Manager Approval (Returns ≥ ₱100)
- **Action**: Process return over ₱100
- **Expected**: Return status = "Pending Approval"
- **Admin Test**: Login as Admin and approve return

#### 6. Inventory Updates
- **Action**: Check product inventory after approved return
- **Expected**: `quantity_on_hand` increased for restockable items
- **Database Check**: New `inventory_adjustments` record created

### API Testing Endpoints

#### Test Returns API Directly

```bash
# 1. Find sale by receipt
curl -X GET "http://localhost/HighLandFreshApp/api/ReturnsAPI.php?operation=findSaleByReceipt&receipt_number=SALE20250001" \
     -H "Cookie: PHPSESSID=your_session_id"

# 2. Create return
curl -X POST "http://localhost/HighLandFreshApp/api/ReturnsAPI.php" \
     -H "Content-Type: application/json" \
     -H "Cookie: PHPSESSID=your_session_id" \
     -d '{
       "sale_id": 1,
       "reason": "Defective Product",
       "items": [
         {
           "sale_item_id": 1,
           "returned_quantity": 1,
           "condition_type": "Good",
           "restock_eligible": true
         }
       ]
     }'

# 3. Get return history
curl -X GET "http://localhost/HighLandFreshApp/api/ReturnsAPI.php?operation=getReturnHistory" \
     -H "Cookie: PHPSESSID=your_session_id"
```

### Database Verification Queries

```sql
-- Check recent returns
SELECT * FROM returns ORDER BY return_date DESC LIMIT 5;

-- Check return items
SELECT ri.*, p.name as product_name 
FROM return_items ri 
LEFT JOIN products p ON ri.product_id = p.product_id 
ORDER BY ri.return_item_id DESC LIMIT 10;

-- Check inventory adjustments from returns
SELECT * FROM inventory_adjustments 
WHERE reference_type = 'Return' 
ORDER BY created_at DESC LIMIT 5;

-- Check sales available for return
SELECT s.sale_id, s.sale_number, s.total_amount, s.sale_date
FROM sales s
WHERE s.status_id = (SELECT status_id FROM transaction_statuses WHERE status_name = 'Completed')
AND s.sale_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
ORDER BY s.sale_date DESC;
```

### Browser Console Testing

Open browser developer tools and test JavaScript functions:

```javascript
// Test ReturnsAPI
const returnsAPI = new ReturnsAPI();

// Find sale by receipt
returnsAPI.findSaleByReceipt('SALE20250001')
  .then(data => console.log('Sale found:', data))
  .catch(error => console.error('Error:', error));

// Test ReturnsManager
const returnsManager = new ReturnsManager();
returnsManager.init();

// Check return reasons
console.log('Return reasons:', returnsManager.returnReasons);
```

### Error Scenarios to Test

1. **Authentication Errors**
   - Logged out user → Redirect to login
   - Wrong role (non-cashier/admin) → Access denied

2. **Validation Errors**
   - Empty receipt number → "Please enter a receipt number"
   - Non-existent receipt → "Sale not found or not eligible for return"
   - Old sale (>30 days) → "Not eligible for return"
   - Already fully returned items → "Cannot exceed available stock"

3. **Business Logic Errors**
   - Return more than purchased → Quantity validation
   - Return expired items without permission → Approval required
   - Double return same items → Prevent duplicate returns

### Integration Tests

1. **POS to Returns Flow**
   - Complete sale in POS → Go to Returns → Find receipt → Process return

2. **Multi-User Testing**
   - Cashier creates return → Admin approves return → Verify inventory update

3. **Concurrent Access**
   - Two users trying to return same items simultaneously

### Performance Testing

1. **Large Returns**
   - Process return with 10+ items
   - Check response times

2. **History Loading**
   - Load return history with pagination
   - Test search and filtering

### Browser Compatibility

Test on:
- ✅ Chrome (primary)
- ✅ Firefox  
- ✅ Edge
- ✅ Mobile browsers (tablet POS)

### Keyboard Navigation

Test shortcuts:
- **F1**: Focus receipt input
- **F2**: Show return history  
- **F4**: Go to returns (from POS)
- **Escape**: Clear current return
- **Enter**: Submit receipt lookup

---

## 🐛 Known Issues & Limitations

1. **Current Limitations**:
   - No email/SMS notifications yet
   - Basic return receipt (no printer integration)
   - Simple approval workflow (binary approve/reject)

2. **Future Enhancements**:
   - Batch returns processing
   - Return analytics dashboard
   - Mobile barcode scanning
   - Thermal printer integration

## 📝 Test Results Log

| Test Case | Status | Notes | Date |
|-----------|---------|-------|------|
| Returns page loads | ✅ | All UI elements render correctly | 2025-08-16 |
| Receipt lookup works | ⏳ | Needs testing with real data | - |
| Return processing | ⏳ | Needs API testing | - |
| Inventory updates | ⏳ | Needs database verification | - |
| Manager approval | ⏳ | Needs admin user testing | - |

---

**Testing Status**: Ready for QA Testing
**Last Updated**: August 16, 2025
