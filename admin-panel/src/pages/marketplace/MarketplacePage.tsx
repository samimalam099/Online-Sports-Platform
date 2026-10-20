import React, { useState, useEffect } from 'react';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { EmptyState } from '../../components/common/EmptyState';
import { Modal } from '../../components/common/Modal';
import { marketplaceApi } from '../../api/marketplace.api';
import { ShoppingBag, Package, DollarSign, Plus, RefreshCw, Tag, Trash2, MapPin, Phone, ExternalLink, Eye, Truck, User, Calendar, CheckCircle, Navigation } from 'lucide-react';

export const MarketplacePage: React.FC = () => {
  const [activeTab, setActiveTab] = useState<'products' | 'orders'>('products');
  const [products, setProducts] = useState<any[]>([]);
  const [orders, setOrders] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  // Add Product Modal
  const [modalOpen, setModalOpen] = useState(false);
  const [newProduct, setNewProduct] = useState({
    name: '',
    category: 'Cricket',
    price: '',
    stock: '',
    imageUrl: '',
    description: '',
  });
  const [submitting, setSubmitting] = useState(false);

  const fetchData = async () => {
    setLoading(true);
    try {
      if (activeTab === 'products') {
        const res = await marketplaceApi.getProducts();
        setProducts(Array.isArray(res.data) ? res.data : []);
      } else {
        const res = await marketplaceApi.getOrders();
        setOrders(Array.isArray(res.data) ? res.data : []);
      }
    } catch (err) {
      console.error('Failed to load marketplace data:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
  }, [activeTab]);

  const handleCreateProduct = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newProduct.name || !newProduct.price) return;
    setSubmitting(true);
    try {
      await marketplaceApi.createProduct({
        name: newProduct.name,
        category: newProduct.category,
        price: parseFloat(newProduct.price),
        stock: parseInt(newProduct.stock, 10) || 0,
        imageUrl: newProduct.imageUrl || undefined,
        description: newProduct.description || undefined,
      });
      setModalOpen(false);
      setNewProduct({ name: '', category: 'Cricket', price: '', stock: '', imageUrl: '', description: '' });
      fetchData();
    } catch (err) {
      console.error('Failed to create product:', err);
    } finally {
      setSubmitting(false);
    }
  };

  const [deletingId, setDeletingId] = useState<string | null>(null);

  const handleDeleteProduct = async (id: string, name: string) => {
    if (!id || id === 'undefined') return;
    if (!window.confirm(`Are you sure you want to permanently delete "${name}" from the catalog?`)) return;
    setDeletingId(id);
    try {
      await marketplaceApi.deleteProduct(id);
      fetchData();
    } catch (err) {
      console.error('Failed to delete product:', err);
      alert('Failed to delete product. Please try again.');
    } finally {
      setDeletingId(null);
    }
  };

  // Selected Order for Details & Dispatch Modal
  const [selectedOrder, setSelectedOrder] = useState<any | null>(null);
  const [orderStatusUpdating, setOrderStatusUpdating] = useState(false);
  const [orderStatusInput, setOrderStatusInput] = useState('CONFIRMED');
  const [courierNameInput, setCourierNameInput] = useState('BlueDart Express');
  const [trackingNumberInput, setTrackingNumberInput] = useState('');

  useEffect(() => {
    if (selectedOrder) {
      setOrderStatusInput(selectedOrder.status || 'CONFIRMED');
      setCourierNameInput(selectedOrder.courierName || 'BlueDart Express');
      setTrackingNumberInput(selectedOrder.trackingNumber || '');
    }
  }, [selectedOrder]);

  const handleUpdateOrderStatus = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedOrder) return;
    setOrderStatusUpdating(true);
    try {
      await marketplaceApi.updateOrderStatus(
        selectedOrder.id,
        orderStatusInput,
        courierNameInput || undefined,
        trackingNumberInput || undefined,
      );
      setSelectedOrder(null);
      fetchData();
    } catch (err) {
      console.error('Failed to update order status:', err);
      alert('Failed to update order status. Please try again.');
    } finally {
      setOrderStatusUpdating(false);
    }
  };

  const totalProducts = products.length;
  const totalStock = products.reduce((acc, p) => acc + (p.stock || 0), 0);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Marketplace & E-Commerce</h2>
          <p className="text-xs text-slate-400 mt-1">Sports equipment catalog and order moderation.</p>
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={() => setModalOpen(true)}
            className="px-3 py-1.5 bg-blue-600 hover:bg-blue-500 text-white text-xs font-medium rounded-lg transition-colors flex items-center gap-1.5 shadow-lg shadow-blue-600/20"
          >
            <Plus className="w-4 h-4" /> Add Product
          </button>
          <button
            onClick={fetchData}
            className="px-3 py-1.5 bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-medium rounded-lg transition-colors flex items-center gap-2"
          >
            <RefreshCw className="w-3.5 h-3.5" /> Refresh
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-blue-600/10 text-blue-500 rounded-xl border border-blue-500/20">
            <ShoppingBag className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Catalog Products</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">{totalProducts}</p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-emerald-600/10 text-emerald-500 rounded-xl border border-emerald-500/20">
            <Package className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Total Stock Items</p>
            <p className="text-2xl font-bold text-emerald-400 mt-0.5">{totalStock}</p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-purple-600/10 text-purple-500 rounded-xl border border-purple-500/20">
            <Tag className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Active Categories</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">
              {new Set(products.map((p) => p.category)).size || 1}
            </p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-amber-600/10 text-amber-500 rounded-xl border border-amber-500/20">
            <DollarSign className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Total Orders</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">{orders.length}</p>
          </div>
        </Card>
      </div>

      <div className="flex border-b border-slate-800 gap-4 text-sm font-semibold">
        <button
          onClick={() => setActiveTab('products')}
          className={`pb-3 transition-colors border-b-2 ${
            activeTab === 'products' ? 'border-blue-500 text-blue-400' : 'border-transparent text-slate-400 hover:text-slate-200'
          }`}
        >
          Product Catalog ({products.length})
        </button>
        <button
          onClick={() => setActiveTab('orders')}
          className={`pb-3 transition-colors border-b-2 ${
            activeTab === 'orders' ? 'border-blue-500 text-blue-400' : 'border-transparent text-slate-400 hover:text-slate-200'
          }`}
        >
          Orders & Moderation ({orders.length})
        </button>
      </div>

      <Card>
        {activeTab === 'products' ? (
          loading ? (
            <div className="p-12 text-center text-xs text-slate-400">Loading products catalog...</div>
          ) : products.length === 0 ? (
            <EmptyState
              icon={<Package className="w-10 h-10 text-slate-600" />}
              title="No Products in Catalog"
              description="Click 'Add Product' above to list new sports equipment in the marketplace."
            />
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="border-b border-slate-800 text-[11px] font-semibold text-slate-400 uppercase tracking-wider bg-slate-900/50">
                    <th className="px-4 py-3">Product Name</th>
                    <th className="px-4 py-3">Category</th>
                    <th className="px-4 py-3">Price</th>
                    <th className="px-4 py-3">Stock Level</th>
                    <th className="px-4 py-3">Status</th>
                    <th className="px-4 py-3 text-right">Action</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-800/60 text-xs">
                  {products.map((p) => (
                    <tr key={p.id} className="hover:bg-slate-800/40 transition-colors">
                      <td className="px-4 py-3.5">
                        <p className="font-semibold text-slate-100">{p.name}</p>
                        <p className="text-[11px] text-slate-400 line-clamp-1">{p.description || 'No description'}</p>
                      </td>
                      <td className="px-4 py-3.5 text-xs text-slate-300">
                        <Badge variant="neutral">{p.category}</Badge>
                      </td>
                      <td className="px-4 py-3.5 text-xs font-bold text-emerald-400">₹{p.price}</td>
                      <td className="px-4 py-3.5 text-xs text-slate-200">
                        {p.stock} units
                      </td>
                      <td className="px-4 py-3.5">
                        <Badge variant={p.status === 'ACTIVE' ? 'success' : 'danger'}>{p.status}</Badge>
                      </td>
                      <td className="px-4 py-3.5 text-right">
                        <button
                          onClick={() => handleDeleteProduct(p.id, p.name)}
                          disabled={deletingId === p.id}
                          className="px-2.5 py-1 text-red-400 hover:text-white bg-red-500/10 hover:bg-red-600 rounded-lg transition-all inline-flex items-center gap-1.5 text-xs font-medium border border-red-500/20 disabled:opacity-50"
                          title="Delete Product"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                          {deletingId === p.id ? 'Deleting...' : 'Delete'}
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )
        ) : (
          loading ? (
            <div className="p-12 text-center text-xs text-slate-400">Loading orders...</div>
          ) : orders.length === 0 ? (
            <EmptyState
              icon={<ShoppingBag className="w-10 h-10 text-slate-600" />}
              title="No Customer Orders Yet"
              description="Orders placed via mobile app marketplace will appear here for processing."
            />
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="border-b border-slate-800 text-[11px] font-semibold text-slate-400 uppercase tracking-wider bg-slate-900/50">
                    <th className="px-4 py-3">Order # / Date</th>
                    <th className="px-4 py-3">Customer Contact</th>
                    <th className="px-4 py-3 min-w-[280px]">Delivery Address (Kaha Le Jana Hai)</th>
                    <th className="px-4 py-3">Items</th>
                    <th className="px-4 py-3">Amount</th>
                    <th className="px-4 py-3">Status</th>
                    <th className="px-4 py-3 text-right">Action</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-800/60 text-xs">
                  {orders.map((o) => {
                    const custName = o.shippingAddress?.name || o.user?.name || 'Customer';
                    const custPhone = o.shippingAddress?.phone || o.user?.mobile || '';
                    const addr = o.shippingAddress;
                    const addrLine1 = addr?.addressLine1 || '';
                    const addrLine2 = addr?.addressLine2 ? `${addr.addressLine2}, ` : '';
                    const landmark = addr?.landmark ? `Near ${addr.landmark}, ` : '';
                    const locationCityState = [addr?.city, addr?.state, addr?.postalCode ? `PIN: ${addr.postalCode}` : ''].filter(Boolean).join(', ');
                    const fullAddressText = [addrLine1, addrLine2, landmark, locationCityState].filter(Boolean).join(' ');
                    const mapsUrl = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(fullAddressText || locationCityState || custName)}`;

                    return (
                      <tr key={o.id} className="hover:bg-slate-800/40 transition-colors">
                        <td className="px-4 py-3.5">
                          <p className="font-mono font-bold text-slate-100">{o.orderNumber || o.id.slice(0, 8)}</p>
                          <p className="text-[11px] text-slate-400 mt-0.5">
                            {new Date(o.createdAt).toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric' })}
                          </p>
                          <span className="inline-block mt-1 px-1.5 py-0.5 text-[10px] font-medium bg-slate-800 text-slate-300 rounded border border-slate-700">
                            {o.paymentMethod || 'COD'}
                          </span>
                        </td>
                        <td className="px-4 py-3.5">
                          <p className="font-semibold text-slate-100 flex items-center gap-1.5">
                            <User className="w-3.5 h-3.5 text-blue-400 shrink-0" />
                            {custName}
                          </p>
                          {custPhone ? (
                            <a
                              href={`tel:${custPhone}`}
                              className="text-xs text-blue-400 hover:text-blue-300 flex items-center gap-1.5 mt-1 font-medium group"
                              title="Click to Call Customer"
                            >
                              <Phone className="w-3.5 h-3.5 text-emerald-400 group-hover:scale-110 transition-transform" />
                              <span>{custPhone}</span>
                            </a>
                          ) : (
                            <span className="text-[11px] text-slate-500 mt-1 block">No phone</span>
                          )}
                          {o.user?.email && (
                            <p className="text-[11px] text-slate-400 mt-0.5 truncate max-w-[140px]">{o.user.email}</p>
                          )}
                        </td>
                        <td className="px-4 py-3.5">
                          {addr ? (
                            <div className="space-y-1">
                              <div className="flex items-center gap-1.5">
                                <Badge variant="neutral" className="text-[10px] px-1.5 py-0">
                                  {addr.addressType || 'HOME'}
                                </Badge>
                                <span className="font-semibold text-slate-200 text-xs">
                                  {addr.city}, {addr.state} - {addr.postalCode}
                                </span>
                              </div>
                              <p className="text-xs text-slate-300 font-medium">
                                {addr.addressLine1}
                                {addr.addressLine2 ? `, ${addr.addressLine2}` : ''}
                              </p>
                              {addr.landmark && (
                                <p className="text-[11px] text-amber-400/90 font-medium">
                                  Landmark: {addr.landmark}
                                </p>
                              )}
                              <a
                                href={mapsUrl}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="inline-flex items-center gap-1.5 text-[11px] font-medium text-emerald-400 hover:text-emerald-300 bg-emerald-500/10 hover:bg-emerald-500/20 px-2 py-1 rounded-md border border-emerald-500/30 transition-all mt-1"
                              >
                                <MapPin className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
                                <span>Open Google Maps Navigation</span>
                                <ExternalLink className="w-2.5 h-2.5" />
                              </a>
                            </div>
                          ) : (
                            <span className="text-slate-500 italic text-xs">Address not provided</span>
                          )}
                        </td>
                        <td className="px-4 py-3.5 text-xs text-slate-200">
                          <p className="font-semibold text-slate-100">{o.items?.length || 1} item(s)</p>
                          <div className="text-[11px] text-slate-400 mt-0.5 space-y-0.5 max-w-[180px]">
                            {o.items?.map((item: any, idx: number) => (
                              <p key={idx} className="truncate">
                                • {item.productName || item.product?.name || 'Product'} (x{item.quantity || 1})
                              </p>
                            ))}
                          </div>
                        </td>
                        <td className="px-4 py-3.5 text-xs font-bold text-emerald-400 whitespace-nowrap">
                          ₹{o.totalAmount}
                        </td>
                        <td className="px-4 py-3.5">
                          <Badge
                            variant={
                              o.status === 'DELIVERED'
                                ? 'success'
                                : o.status === 'CANCELLED'
                                ? 'danger'
                                : o.status === 'SHIPPED'
                                ? 'info'
                                : 'warning'
                            }
                          >
                            {o.status}
                          </Badge>
                          {o.courierName && (
                            <p className="text-[10px] text-slate-400 mt-1 truncate max-w-[100px]">
                              {o.courierName}
                            </p>
                          )}
                        </td>
                        <td className="px-4 py-3.5 text-right whitespace-nowrap">
                          <button
                            onClick={() => setSelectedOrder(o)}
                            className="px-2.5 py-1.5 bg-blue-600 hover:bg-blue-500 text-white rounded-lg text-xs font-medium inline-flex items-center gap-1.5 shadow-sm transition-colors"
                          >
                            <Eye className="w-3.5 h-3.5" />
                            <span>Details</span>
                          </button>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )
        )}
      </Card>

      <Modal isOpen={modalOpen} onClose={() => setModalOpen(false)} title="Add New Marketplace Product">
        <form onSubmit={handleCreateProduct} className="space-y-4">
          <div>
            <label className="block text-xs font-medium text-slate-300 mb-1">Product Name</label>
            <input
              type="text"
              required
              value={newProduct.name}
              onChange={(e) => setNewProduct({ ...newProduct, name: e.target.value })}
              placeholder="e.g. Kookaburra Cricket Bat"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-100"
            />
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-slate-300 mb-1">Category</label>
              <select
                value={newProduct.category}
                onChange={(e) => setNewProduct({ ...newProduct, category: e.target.value })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-100"
              >
                <option value="Cricket">Cricket</option>
                <option value="Tennis">Tennis</option>
                <option value="Football">Football</option>
                <option value="Badminton">Badminton</option>
                <option value="Apparel">Apparel</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-300 mb-1">Price (₹)</label>
              <input
                type="number"
                required
                value={newProduct.price}
                onChange={(e) => setNewProduct({ ...newProduct, price: e.target.value })}
                placeholder="4999"
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-100"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-slate-300 mb-1">Stock Quantity</label>
            <input
              type="number"
              value={newProduct.stock}
              onChange={(e) => setNewProduct({ ...newProduct, stock: e.target.value })}
              placeholder="10"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-100"
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-slate-300 mb-1">Description</label>
            <textarea
              value={newProduct.description}
              onChange={(e) => setNewProduct({ ...newProduct, description: e.target.value })}
              placeholder="Product specifications..."
              rows={3}
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-100"
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setModalOpen(false)}
              className="px-3 py-1.5 bg-slate-800 hover:bg-slate-700 text-slate-300 text-xs font-medium rounded-lg"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={submitting}
              className="px-4 py-1.5 bg-blue-600 hover:bg-blue-500 text-white text-xs font-medium rounded-lg disabled:opacity-50"
            >
              {submitting ? 'Creating...' : 'Save Product'}
            </button>
          </div>
        </form>
      </Modal>

      {/* Complete Order & Destination Details Modal */}
      {selectedOrder && (
        <Modal
          isOpen={!!selectedOrder}
          onClose={() => setSelectedOrder(null)}
          title={`Order Details: ${selectedOrder.orderNumber || selectedOrder.id.slice(0, 8)}`}
        >
          <div className="space-y-4 max-h-[75vh] overflow-y-auto pr-1">
            {/* Customer & Delivery Address Card */}
            <div className="p-3.5 bg-slate-950 border border-slate-800 rounded-xl space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-[11px] font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                  <User className="w-3.5 h-3.5 text-blue-400" /> Customer Information
                </span>
                <Badge variant="neutral" className="text-[10px]">
                  {selectedOrder.shippingAddress?.addressType || 'HOME'}
                </Badge>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 text-xs">
                <div>
                  <p className="text-slate-400 text-[11px]">Customer Name</p>
                  <p className="font-semibold text-slate-100">
                    {selectedOrder.shippingAddress?.name || selectedOrder.user?.name || 'Customer'}
                  </p>
                </div>
                <div>
                  <p className="text-slate-400 text-[11px]">Contact Phone</p>
                  {selectedOrder.shippingAddress?.phone || selectedOrder.user?.mobile ? (
                    <a
                      href={`tel:${selectedOrder.shippingAddress?.phone || selectedOrder.user?.mobile}`}
                      className="font-bold text-emerald-400 hover:underline flex items-center gap-1 mt-0.5"
                    >
                      <Phone className="w-3 h-3" />
                      {selectedOrder.shippingAddress?.phone || selectedOrder.user?.mobile}
                    </a>
                  ) : (
                    <p className="text-slate-500">Not provided</p>
                  )}
                </div>
              </div>

              <div className="pt-2 border-t border-slate-800/80">
                <p className="text-slate-400 text-[11px] font-semibold mb-1 flex items-center gap-1">
                  <MapPin className="w-3.5 h-3.5 text-red-400" /> Complete Delivery Address (Destination / Kaha Le Jana Hai)
                </p>
                {selectedOrder.shippingAddress ? (
                  <div className="space-y-1 text-xs text-slate-200 bg-slate-900/60 p-2.5 rounded-lg border border-slate-800">
                    <p className="font-medium text-slate-100">
                      {selectedOrder.shippingAddress.addressLine1}
                      {selectedOrder.shippingAddress.addressLine2 ? `, ${selectedOrder.shippingAddress.addressLine2}` : ''}
                    </p>
                    {selectedOrder.shippingAddress.landmark && (
                      <p className="text-amber-400/90 text-[11px]">
                        Landmark: {selectedOrder.shippingAddress.landmark}
                      </p>
                    )}
                    <p className="font-semibold text-slate-300">
                      {selectedOrder.shippingAddress.city}, {selectedOrder.shippingAddress.state} - {selectedOrder.shippingAddress.postalCode}
                    </p>
                    <div className="pt-2">
                      <a
                        href={`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(
                          [
                            selectedOrder.shippingAddress.addressLine1,
                            selectedOrder.shippingAddress.addressLine2,
                            selectedOrder.shippingAddress.landmark,
                            selectedOrder.shippingAddress.city,
                            selectedOrder.shippingAddress.state,
                            selectedOrder.shippingAddress.postalCode,
                          ]
                            .filter(Boolean)
                            .join(', ')
                        )}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1.5 text-xs font-semibold text-emerald-400 hover:text-emerald-300 bg-emerald-500/10 hover:bg-emerald-500/20 px-3 py-1.5 rounded-lg border border-emerald-500/30 transition-all"
                      >
                        <Navigation className="w-3.5 h-3.5 text-emerald-400" />
                        <span>Navigate in Google Maps</span>
                        <ExternalLink className="w-3 h-3" />
                      </a>
                    </div>
                  </div>
                ) : (
                  <p className="text-slate-500 text-xs italic">No shipping address recorded</p>
                )}
              </div>
            </div>

            {/* Ordered Products Breakdown */}
            <div className="p-3.5 bg-slate-950 border border-slate-800 rounded-xl space-y-2">
              <span className="text-[11px] font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                <Package className="w-3.5 h-3.5 text-emerald-400" /> Items in Order ({selectedOrder.items?.length || 0})
              </span>
              <div className="divide-y divide-slate-800/80">
                {selectedOrder.items?.map((item: any, idx: number) => (
                  <div key={idx} className="py-2 flex items-center justify-between text-xs">
                    <div>
                      <p className="font-semibold text-slate-100">
                        {item.productName || item.product?.name || 'Product'}
                      </p>
                      <p className="text-[11px] text-slate-400">
                        Qty: {item.quantity || 1} × ₹{item.unitPrice || item.price || 0}
                        {item.variantName ? ` • ${item.variantName}` : ''}
                      </p>
                    </div>
                    <span className="font-bold text-slate-200">
                      ₹{(item.quantity || 1) * (item.unitPrice || item.price || 0)}
                    </span>
                  </div>
                ))}
              </div>

              {/* Price Breakdown */}
              <div className="pt-2 border-t border-slate-800 text-xs space-y-1">
                <div className="flex justify-between text-slate-400">
                  <span>Subtotal</span>
                  <span>₹{selectedOrder.subtotal || selectedOrder.totalAmount}</span>
                </div>
                {selectedOrder.discount > 0 && (
                  <div className="flex justify-between text-emerald-400">
                    <span>Discount</span>
                    <span>-₹{selectedOrder.discount}</span>
                  </div>
                )}
                <div className="flex justify-between text-slate-400">
                  <span>Delivery Fee</span>
                  <span>{selectedOrder.deliveryFee ? `₹${selectedOrder.deliveryFee}` : 'FREE'}</span>
                </div>
                <div className="flex justify-between font-bold text-slate-100 pt-1 border-t border-slate-800 text-sm">
                  <span>Final Total</span>
                  <span className="text-emerald-400">₹{selectedOrder.totalAmount}</span>
                </div>
              </div>
            </div>

            {/* Dispatch & Order Status Moderation Form */}
            <form onSubmit={handleUpdateOrderStatus} className="p-3.5 bg-slate-950 border border-slate-800 rounded-xl space-y-3">
              <span className="text-[11px] font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                <Truck className="w-3.5 h-3.5 text-amber-400" /> Delivery Status & Dispatch Tracking
              </span>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs">
                <div>
                  <label className="block text-slate-300 font-medium mb-1">Update Order Status</label>
                  <select
                    value={orderStatusInput}
                    onChange={(e) => setOrderStatusInput(e.target.value)}
                    className="w-full bg-slate-900 border border-slate-800 rounded-lg px-2.5 py-1.5 text-xs text-slate-100 focus:outline-none focus:border-blue-500"
                  >
                    <option value="PENDING">PENDING</option>
                    <option value="CONFIRMED">CONFIRMED</option>
                    <option value="PROCESSING">PROCESSING (Packing)</option>
                    <option value="SHIPPED">SHIPPED (Out for Delivery)</option>
                    <option value="DELIVERED">DELIVERED</option>
                    <option value="CANCELLED">CANCELLED</option>
                  </select>
                </div>
                <div>
                  <label className="block text-slate-300 font-medium mb-1">Courier / Delivery Partner</label>
                  <input
                    type="text"
                    value={courierNameInput}
                    onChange={(e) => setCourierNameInput(e.target.value)}
                    placeholder="e.g. BlueDart Express, Delhivery"
                    className="w-full bg-slate-900 border border-slate-800 rounded-lg px-2.5 py-1.5 text-xs text-slate-100 focus:outline-none focus:border-blue-500"
                  />
                </div>
              </div>

              <div>
                <label className="block text-slate-300 font-medium mb-1 text-xs">AWB / Tracking Number</label>
                <input
                  type="text"
                  value={trackingNumberInput}
                  onChange={(e) => setTrackingNumberInput(e.target.value)}
                  placeholder="e.g. TRK71201591"
                  className="w-full bg-slate-900 border border-slate-800 rounded-lg px-2.5 py-1.5 text-xs text-slate-100 focus:outline-none focus:border-blue-500 font-mono"
                />
              </div>

              <div className="flex justify-end gap-2 pt-1">
                <button
                  type="button"
                  onClick={() => setSelectedOrder(null)}
                  className="px-3 py-1.5 bg-slate-800 hover:bg-slate-700 text-slate-300 text-xs font-medium rounded-lg"
                >
                  Close
                </button>
                <button
                  type="submit"
                  disabled={orderStatusUpdating}
                  className="px-4 py-1.5 bg-blue-600 hover:bg-blue-500 text-white text-xs font-semibold rounded-lg shadow-sm disabled:opacity-50"
                >
                  {orderStatusUpdating ? 'Updating...' : 'Save & Update Dispatch'}
                </button>
              </div>
            </form>
          </div>
        </Modal>
      )}
    </div>
  );
};
