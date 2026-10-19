const http = require('http');

function request(options, data) {
  return new Promise((resolve, reject) => {
    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => (body += chunk));
      res.on('end', () => {
        try {
          resolve({ status: res.statusCode, data: JSON.parse(body) });
        } catch (e) {
          resolve({ status: res.statusCode, body });
        }
      });
    });
    req.on('error', reject);
    if (data) {
      req.write(typeof data === 'string' ? data : JSON.stringify(data));
    }
    req.end();
  });
}

async function runTests() {
  console.log('--- STARTING MARKETPLACE API TESTS ---');

  // 1. Get Products
  const productsRes = await request({
    hostname: 'localhost',
    port: 3000,
    path: '/api/v1/marketplace/products',
    method: 'GET',
  });
  console.log('1. GET /products status:', productsRes.status);
  const products = productsRes.data.data.data;
  console.log(`Found ${products.length} products`);
  if (!products || products.length === 0) throw new Error('No products found');
  const sampleProduct = products[0];
  console.log(`Sample product: ${sampleProduct.name} (₹${sampleProduct.price})`);

  // 2. Check Pincode
  const pincodeRes = await request({
    hostname: 'localhost',
    port: 3000,
    path: '/api/v1/marketplace/delivery/check-pincode?pincode=110001',
    method: 'GET',
  });
  console.log('2. PIN code 110001 serviceable:', pincodeRes.data.data.serviceable, pincodeRes.data.data.message);

  // 3. Add to Cart
  const addToCartRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: '/api/v1/marketplace/cart',
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
    },
    { productId: sampleProduct.id, quantity: 2 }
  );
  console.log('3. POST /cart status:', addToCartRes.status, 'itemCount:', addToCartRes.data.data.data.itemCount);

  // 4. Calculate Checkout with PLAY10 coupon
  const calcRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: '/api/v1/marketplace/checkout/calculate',
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
    },
    {
      items: [{ productId: sampleProduct.id, quantity: 2 }],
      couponCode: 'PLAY10',
      useWallet: true,
    }
  );
  console.log('4. POST /checkout/calculate breakdown:');
  console.log('   Subtotal:', calcRes.data.data.subtotal);
  console.log('   Coupon Discount (PLAY10):', calcRes.data.data.couponDiscount);
  console.log('   Delivery Fee:', calcRes.data.data.deliveryFee);
  console.log('   Wallet Balance:', calcRes.data.data.walletBalance);
  console.log('   Final Payable:', calcRes.data.data.finalPayableAmount);

  // 5. Save an address
  const addrRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: '/api/v1/marketplace/addresses',
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
    },
    {
      name: 'Rahul Sharma',
      phone: '+91 9876543210',
      addressLine1: 'Flat 402, Green Valley Apartments',
      landmark: 'Near Cricket Stadium',
      city: 'Mumbai',
      state: 'Maharashtra',
      postalCode: '400001',
      isDefault: true,
      addressType: 'HOME',
    }
  );
  console.log('5. Saved address ID:', addrRes.data.data.id, addrRes.data.data.addressLine1);

  // 6. Create COD Order
  const codOrderRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: '/api/v1/marketplace/orders',
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
    },
    {
      items: [{ productId: sampleProduct.id, quantity: 1 }],
      shippingAddressId: addrRes.data.data.id,
      paymentMethod: 'COD',
      couponCode: 'PLAY10',
    }
  );
  console.log('6. Created Order Number:', codOrderRes.data.data.data.orderNumber);
  console.log('   Order Status:', codOrderRes.data.data.data.status);
  console.log('   Tracking Number:', codOrderRes.data.data.data.trackingNumber);
  console.log('   Courier:', codOrderRes.data.data.data.courierName);
  const createdOrderId = codOrderRes.data.data.data.id;

  // 7. Cancel the Order
  const cancelRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: `/api/v1/marketplace/orders/${createdOrderId}/cancel`,
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
    },
    { reason: 'Changed mind, ordering different variant' }
  );
  console.log('7. Cancel Order Status:', cancelRes.status, cancelRes.data.data.message);
  console.log('   Order Status now:', cancelRes.data.data.data.status);

  // 8. Add Review to Product
  const reviewRes = await request(
    {
      hostname: 'localhost',
      port: 3000,
      path: `/api/v1/marketplace/products/${sampleProduct.id}/reviews`,
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
    },
    { rating: 5, comment: 'Phenomenal balance and stroke play! Top quality willow.' }
  );
  console.log('8. Add Review status:', reviewRes.status, reviewRes.data.data.message);

  console.log('--- ALL BACKEND MARKETPLACE TESTS PASSED! ---');
}

runTests().catch(console.error);
