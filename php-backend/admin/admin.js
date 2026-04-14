// Admin Panel JavaScript

// Page navigation
function showPage(pageName) {
    // Hide all pages
    const pages = document.querySelectorAll('.page-content');
    pages.forEach(page => {
        page.style.display = 'none';
    });
    
    // Show selected page
    const selectedPage = document.getElementById(pageName + '-page');
    if (selectedPage) {
        selectedPage.style.display = 'block';
    }
    
    // Update active nav link
    const navLinks = document.querySelectorAll('.nav-link');
    navLinks.forEach(link => {
        link.classList.remove('active');
    });
    
    const activeLink = document.querySelector(`[href="#${pageName}"]`);
    if (activeLink) {
        activeLink.classList.add('active');
    }
    
    // Load data for specific pages
    if (pageName === 'users') {
        loadUsers();
    } else if (pageName === 'products') {
        loadProducts();
    } else if (pageName === 'reports') {
        loadReports();
    }
}

// Load users from API
async function loadUsers() {
    try {
        const response = await fetch('../api/users.php');
        const data = await response.json();
        
        if (data.success) {
            const usersTable = document.getElementById('users-table');
            usersTable.innerHTML = '';
            
            data.data.users.forEach(user => {
                const row = document.createElement('tr');
                row.innerHTML = `
                    <td>${user.id}</td>
                    <td>${user.name}</td>
                    <td>${user.email}</td>
                    <td>${new Date(user.created_at).toLocaleDateString('ar-SA')}</td>
                    <td>
                        <button class="btn btn-sm btn-warning" onclick="editUser(${user.id})">
                            <i class="fas fa-edit"></i>
                        </button>
                        <button class="btn btn-sm btn-danger" onclick="deleteUser(${user.id})">
                            <i class="fas fa-trash"></i>
                        </button>
                    </td>
                `;
                usersTable.appendChild(row);
            });
        } else {
            console.error('Failed to load users:', data.message);
        }
    } catch (error) {
        console.error('Error loading users:', error);
    }
}

// Show add user modal
function showAddUserModal() {
    const modal = new bootstrap.Modal(document.getElementById('addUserModal'));
    modal.show();
}

// Add new user
async function addUser() {
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;
    const password = document.getElementById('userPassword').value;
    
    if (!name || !email || !password) {
        alert('Please fill all fields');
        return;
    }
    
    try {
        const response = await fetch('../api/users.php', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                name: name,
                email: email,
                password: password
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            // Close modal
            const modal = bootstrap.Modal.getInstance(document.getElementById('addUserModal'));
            modal.hide();
            
            // Clear form
            document.getElementById('addUserForm').reset();
            
            // Reload users
            loadUsers();
            
            // Show success message
            showNotification('User added successfully', 'success');
        } else {
            showNotification(data.message || 'Failed to add user', 'error');
        }
    } catch (error) {
        console.error('Error adding user:', error);
        showNotification('An error occurred while adding user', 'error');
    }
}

// Edit user (placeholder)
function editUser(userId) {
    showNotification('Edit user functionality coming soon', 'info');
}

// Delete user
async function deleteUser(userId) {
    if (!confirm('Are you sure you want to delete this user?')) {
        return;
    }
    
    try {
        const response = await fetch('../api/users.php', {
            method: 'DELETE',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                id: userId
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            loadUsers();
            showNotification('User deleted successfully', 'success');
        } else {
            showNotification(data.message || 'Failed to delete user', 'error');
        }
    } catch (error) {
        console.error('Error deleting user:', error);
        showNotification('An error occurred while deleting user', 'error');
    }
}

// Show notification
function showNotification(message, type) {
    const alertDiv = document.createElement('div');
    alertDiv.className = `alert alert-${type === 'error' ? 'danger' : type} alert-dismissible fade show`;
    alertDiv.innerHTML = `
        ${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    const container = document.querySelector('.main-content');
    container.insertBefore(alertDiv, container.firstChild);
    
    // Auto dismiss after 5 seconds
    setTimeout(() => {
        alertDiv.remove();
    }, 5000);
}

// Initialize dashboard on page load
document.addEventListener('DOMContentLoaded', function() {
    // Load dashboard statistics
    loadDashboardStats();
});

// Load products from API
async function loadProducts() {
    try {
        const response = await fetch('../api/products.php');
        const data = await response.json();
        
        if (data.success) {
            window.allProducts = data.data.products; // Store all products for filtering
            displayProducts(window.allProducts);
            
            // Setup search and filter listeners
            setupProductFilters();
        } else {
            console.error('Failed to load products:', data.message);
        }
    } catch (error) {
        console.error('Error loading products:', error);
    }
}

// Display products in table
function displayProducts(products) {
    const productsTable = document.getElementById('products-table');
    productsTable.innerHTML = '';
    
    products.forEach(product => {
        const stockStatus = getStockStatus(product.stock);
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>
                <img src="${product.image}" alt="${product.name}" style="width: 50px; height: 50px; object-fit: cover; border-radius: 8px;">
            </td>
            <td>
                <strong>${product.name}</strong><br>
                <small class="text-muted">${product.description.substring(0, 50)}...</small>
            </td>
            <td><span class="badge bg-info">${product.category}</span></td>
            <td><strong>$${product.price.toFixed(2)}</strong></td>
            <td>${product.stock}</td>
            <td>${stockStatus}</td>
            <td>
                <button class="btn btn-sm btn-warning" onclick="editProduct(${product.id})">
                    <i class="fas fa-edit"></i>
                </button>
                <button class="btn btn-sm btn-danger" onclick="deleteProduct(${product.id})">
                    <i class="fas fa-trash"></i>
                </button>
            </td>
        `;
        productsTable.appendChild(row);
    });
}

// Setup product search and filters
function setupProductFilters() {
    const searchInput = document.getElementById('productSearch');
    const categoryFilter = document.getElementById('categoryFilter');
    const stockFilter = document.getElementById('stockFilter');
    
    if (searchInput) {
        searchInput.addEventListener('input', filterProducts);
    }
    if (categoryFilter) {
        categoryFilter.addEventListener('change', filterProducts);
    }
    if (stockFilter) {
        stockFilter.addEventListener('change', filterProducts);
    }
}

// Filter products based on search and filters
function filterProducts() {
    if (!window.allProducts) return;
    
    const searchTerm = document.getElementById('productSearch').value.toLowerCase();
    const categoryFilter = document.getElementById('categoryFilter').value;
    const stockFilter = document.getElementById('stockFilter').value;
    
    let filteredProducts = window.allProducts.filter(product => {
        // Search filter
        const matchesSearch = product.name.toLowerCase().includes(searchTerm) || 
                              product.description.toLowerCase().includes(searchTerm);
        
        // Category filter
        const matchesCategory = !categoryFilter || product.category === categoryFilter;
        
        // Stock filter
        let matchesStock = true;
        if (stockFilter === 'in-stock') {
            matchesStock = product.stock > 10;
        } else if (stockFilter === 'low-stock') {
            matchesStock = product.stock > 0 && product.stock <= 10;
        } else if (stockFilter === 'out-stock') {
            matchesStock = product.stock === 0;
        }
        
        return matchesSearch && matchesCategory && matchesStock;
    });
    
    displayProducts(filteredProducts);
}

// Get stock status badge
function getStockStatus(stock) {
    if (stock === 0) {
        return '<span class="badge bg-danger">Out of Stock</span>';
    } else if (stock < 10) {
        return '<span class="badge bg-warning">Low Stock</span>';
    } else {
        return '<span class="badge bg-success">In Stock</span>';
    }
}

// Show add product modal
function showAddProductModal() {
    const modal = new bootstrap.Modal(document.getElementById('addProductModal'));
    modal.show();
}

// Add new product
async function addProduct() {
    const name = document.getElementById('productName').value;
    const category = document.getElementById('productCategory').value;
    const description = document.getElementById('productDescription').value;
    const price = parseFloat(document.getElementById('productPrice').value);
    const stock = parseInt(document.getElementById('productStock').value);
    const image = document.getElementById('productImage').value || 'https://via.placeholder.com/150x150';
    
    if (!name || !category || !price || !stock) {
        showNotification('Please fill all required fields', 'error');
        return;
    }
    
    try {
        const response = await fetch('../api/products.php', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                name: name,
                category: category,
                description: description,
                price: price,
                stock: stock,
                image: image
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            // Close modal
            const modal = bootstrap.Modal.getInstance(document.getElementById('addProductModal'));
            modal.hide();
            
            // Clear form
            document.getElementById('addProductForm').reset();
            
            // Reload products
            loadProducts();
            
            // Show success message
            showNotification('Product added successfully', 'success');
        } else {
            showNotification(data.message || 'Failed to add product', 'error');
        }
    } catch (error) {
        console.error('Error adding product:', error);
        showNotification('An error occurred while adding product', 'error');
    }
}

// Edit product
function editProduct(productId) {
    // In a real app, you would fetch product data from API
    // For now, we'll show the modal with empty fields
    document.getElementById('editProductId').value = productId;
    
    const modal = new bootstrap.Modal(document.getElementById('editProductModal'));
    modal.show();
}

// Update product
async function updateProduct() {
    const productId = parseInt(document.getElementById('editProductId').value);
    const name = document.getElementById('editProductName').value;
    const category = document.getElementById('editProductCategory').value;
    const description = document.getElementById('editProductDescription').value;
    const price = parseFloat(document.getElementById('editProductPrice').value);
    const stock = parseInt(document.getElementById('editProductStock').value);
    const image = document.getElementById('editProductImage').value || 'https://via.placeholder.com/150x150';
    
    if (!name || !category || !price || !stock) {
        showNotification('Please fill all required fields', 'error');
        return;
    }
    
    try {
        const response = await fetch('../api/products.php', {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                id: productId,
                name: name,
                category: category,
                description: description,
                price: price,
                stock: stock,
                image: image
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            // Close modal
            const modal = bootstrap.Modal.getInstance(document.getElementById('editProductModal'));
            modal.hide();
            
            // Clear form
            document.getElementById('editProductForm').reset();
            
            // Reload products
            loadProducts();
            
            // Show success message
            showNotification('Product updated successfully', 'success');
        } else {
            showNotification(data.message || 'Failed to update product', 'error');
        }
    } catch (error) {
        console.error('Error updating product:', error);
        showNotification('An error occurred while updating product', 'error');
    }
}

// Delete product
async function deleteProduct(productId) {
    if (!confirm('Are you sure you want to delete this product?')) {
        return;
    }
    
    try {
        const response = await fetch('../api/products.php', {
            method: 'DELETE',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                id: productId
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            loadProducts();
            showNotification('Product deleted successfully', 'success');
        } else {
            showNotification(data.message || 'Failed to delete product', 'error');
        }
    } catch (error) {
        console.error('Error deleting product:', error);
        showNotification('An error occurred while deleting product', 'error');
    }
}

// Load reports data and initialize charts
async function loadReports() {
    try {
        // Load top products
        loadTopProducts();
        
        // Load recent orders
        loadRecentOrders();
        
        // Initialize charts
        initializeRevenueChart();
        initializeCategoryChart();
        
        // Update summary cards with animation
        animateValue('totalRevenue', 0, 45678, 2000, '$');
        animateValue('totalOrders', 0, 1234, 2000);
        animateValue('activeUsers', 0, 892, 2000);
        
    } catch (error) {
        console.error('Error loading reports:', error);
    }
}

// Load top products data
function loadTopProducts() {
    const topProducts = [
        { name: 'iPhone 15 Pro', sales: 234, revenue: 233976.66 },
        { name: 'MacBook Pro M3', sales: 89, revenue: 222499.11 },
        { name: 'Samsung Galaxy S24', sales: 156, revenue: 140398.44 },
        { name: 'iPad Air', sales: 198, revenue: 118796.02 },
        { name: 'AirPods Pro 2', sales: 312, revenue: 77996.88 }
    ];
    
    const topProductsTable = document.getElementById('topProductsTable');
    topProductsTable.innerHTML = '';
    
    topProducts.forEach(product => {
        const row = document.createElement('tr');
        row.innerHTML = `
            <td><strong>${product.name}</strong></td>
            <td>${product.sales}</td>
            <td><strong>$${product.revenue.toFixed(2)}</strong></td>
        `;
        topProductsTable.appendChild(row);
    });
}

// Load recent orders data
function loadRecentOrders() {
    const recentOrders = [
        { id: '#12345', customer: 'Ahmed Mohamed', amount: 1299.99, status: 'completed' },
        { id: '#12346', customer: 'Fatima Al-Rashid', amount: 899.99, status: 'processing' },
        { id: '#12347', customer: 'Omar Hassan', amount: 2499.99, status: 'completed' },
        { id: '#12348', customer: 'Layla Abdullah', amount: 599.99, status: 'pending' },
        { id: '#12349', customer: 'Khalid Saud', amount: 249.99, status: 'completed' }
    ];
    
    const recentOrdersTable = document.getElementById('recentOrdersTable');
    recentOrdersTable.innerHTML = '';
    
    recentOrders.forEach(order => {
        const statusBadge = getStatusBadge(order.status);
        const row = document.createElement('tr');
        row.innerHTML = `
            <td><strong>${order.id}</strong></td>
            <td>${order.customer}</td>
            <td><strong>$${order.amount.toFixed(2)}</strong></td>
            <td>${statusBadge}</td>
        `;
        recentOrdersTable.appendChild(row);
    });
}

// Get status badge HTML
function getStatusBadge(status) {
    const badges = {
        'completed': '<span class="badge bg-success">Completed</span>',
        'processing': '<span class="badge bg-warning">Processing</span>',
        'pending': '<span class="badge bg-info">Pending</span>',
        'cancelled': '<span class="badge bg-danger">Cancelled</span>'
    };
    return badges[status] || '<span class="badge bg-secondary">Unknown</span>';
}

// Initialize revenue chart
function initializeRevenueChart() {
    const ctx = document.getElementById('revenueChart').getContext('2d');
    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
            datasets: [{
                label: 'Revenue',
                data: [12000, 19000, 15000, 25000, 22000, 30000, 28000, 35000, 32000, 38000, 42000, 45678],
                borderColor: 'rgb(102, 126, 234)',
                backgroundColor: 'rgba(102, 126, 234, 0.1)',
                tension: 0.4,
                fill: true
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        callback: function(value) {
                            return '$' + value.toLocaleString();
                        }
                    }
                }
            }
        }
    });
}

// Initialize category chart
function initializeCategoryChart() {
    const ctx = document.getElementById('categoryChart').getContext('2d');
    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: ['Electronics', 'Computers', 'Audio', 'Tablets'],
            datasets: [{
                data: [45, 25, 20, 10],
                backgroundColor: [
                    'rgba(102, 126, 234, 0.8)',
                    'rgba(118, 75, 162, 0.8)',
                    'rgba(255, 193, 7, 0.8)',
                    'rgba(40, 167, 69, 0.8)'
                ],
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}

// Animate numeric values
function animateValue(id, start, end, duration, prefix = '') {
    const element = document.getElementById(id);
    const range = end - start;
    const increment = range / (duration / 16);
    let current = start;
    
    const timer = setInterval(() => {
        current += increment;
        if (current >= end) {
            current = end;
            clearInterval(timer);
        }
        
        if (prefix === '$') {
            element.textContent = prefix + Math.floor(current).toLocaleString();
        } else {
            element.textContent = Math.floor(current).toLocaleString();
        }
    }, 16);
}

// Load dashboard statistics
async function loadDashboardStats() {
    try {
        const response = await fetch('../api/dashboard.php');
        const data = await response.json();
        
        if (data.success) {
            // Update stats cards
            const stats = data.data.stats;
            document.querySelector('.stat-card:nth-child(1) h3').textContent = stats.total_users;
            document.querySelector('.stat-card:nth-child(2) h3').textContent = `$${stats.total_revenue.toLocaleString()}`;
            document.querySelector('.stat-card:nth-child(3) h3').textContent = stats.total_orders;
            document.querySelector('.stat-card:nth-child(4) h3').textContent = stats.total_products;
        }
    } catch (error) {
        console.error('Error loading dashboard stats:', error);
    }
}
