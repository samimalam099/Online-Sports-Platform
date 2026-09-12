import React, { useState, useEffect } from 'react';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { EmptyState } from '../../components/common/EmptyState';
import { Modal } from '../../components/common/Modal';
import { marketplaceApi } from '../../api/marketplace.api';
import { ShoppingBag, Package, DollarSign, Plus, RefreshCw, Tag } from 'lucide-react';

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
                    <th className="px-4 py-3">Order ID</th>
                    <th className="px-4 py-3">Customer</th>
                    <th className="px-4 py-3">Items Count</th>
                    <th className="px-4 py-3">Total Amount</th>
                    <th className="px-4 py-3">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-800/60 text-xs">
                  {orders.map((o) => (
                    <tr key={o.id} className="hover:bg-slate-800/40 transition-colors">
                      <td className="px-4 py-3.5 text-xs font-mono text-slate-300">{o.id.slice(0, 8)}...</td>
                      <td className="px-4 py-3.5 text-xs text-slate-200">{o.user?.name || 'Customer'}</td>
                      <td className="px-4 py-3.5 text-xs text-slate-300">{o.items?.length || 1} items</td>
                      <td className="px-4 py-3.5 text-xs font-bold text-emerald-400">₹{o.totalAmount}</td>
                      <td className="px-4 py-3.5">
                        <Badge variant="info">{o.status}</Badge>
                      </td>
                    </tr>
                  ))}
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
    </div>
  );
};
