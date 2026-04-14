<?php

header('Content-Type: application/json');

// Mock products data (in real app, this would come from database)
$mockProducts = [
    [
        'id' => 1,
        'name' => 'iPhone 15 Pro',
        'description' => 'Latest iPhone with advanced features',
        'price' => 999.99,
        'category' => 'Electronics',
        'stock' => 45,
        'image' => 'https://via.placeholder.com/150x150',
        'created_at' => '2024-01-15 10:30:00'
    ],
    [
        'id' => 2,
        'name' => 'Samsung Galaxy S24',
        'description' => 'Premium Android smartphone',
        'price' => 899.99,
        'category' => 'Electronics',
        'stock' => 32,
        'image' => 'https://via.placeholder.com/150x150',
        'created_at' => '2024-01-20 14:15:00'
    ],
    [
        'id' => 3,
        'name' => 'MacBook Pro M3',
        'description' => 'Professional laptop with M3 chip',
        'price' => 2499.99,
        'category' => 'Computers',
        'stock' => 18,
        'image' => 'https://via.placeholder.com/150x150',
        'created_at' => '2024-02-01 09:45:00'
    ],
    [
        'id' => 4,
        'name' => 'AirPods Pro 2',
        'description' => 'Wireless earbuds with noise cancellation',
        'price' => 249.99,
        'category' => 'Audio',
        'stock' => 67,
        'image' => 'https://via.placeholder.com/150x150',
        'created_at' => '2024-02-10 16:20:00'
    ],
    [
        'id' => 5,
        'name' => 'iPad Air',
        'description' => 'Versatile tablet for work and entertainment',
        'price' => 599.99,
        'category' => 'Tablets',
        'stock' => 28,
        'image' => 'https://via.placeholder.com/150x150',
        'created_at' => '2024-02-15 11:00:00'
    ]
];

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        // Get all products
        sendResponse(true, 'Products retrieved successfully', ['products' => $mockProducts]);
        break;
        
    case 'POST':
        // Create new product
        $data = json_decode(file_get_contents("php://input"));
        
        if (!$data || !isset($data->name) || !isset($data->price) || !isset($data->category)) {
            sendError('Name, price, and category are required');
        }
        
        $name = trim($data->name);
        $price = floatval($data->price);
        $category = trim($data->category);
        $description = isset($data->description) ? trim($data->description) : '';
        $stock = isset($data->stock) ? intval($data->stock) : 0;
        
        // Create new product (in real app, save to database)
        $newProduct = [
            'id' => count($mockProducts) + 1,
            'name' => $name,
            'description' => $description,
            'price' => $price,
            'category' => $category,
            'stock' => $stock,
            'image' => 'https://via.placeholder.com/150x150',
            'created_at' => date('Y-m-d H:i:s')
        ];
        
        sendResponse(true, 'Product created successfully', ['product' => $newProduct]);
        break;
        
    case 'PUT':
        // Update product
        $data = json_decode(file_get_contents("php://input"));
        
        if (!$data || !isset($data->id)) {
            sendError('Product ID is required');
        }
        
        $productId = (int)$data->id;
        
        // Check if product exists in mock data
        $productExists = false;
        foreach ($mockProducts as $product) {
            if ($product['id'] === $productId) {
                $productExists = true;
                break;
            }
        }
        
        if (!$productExists) {
            sendError('Product not found');
        }
        
        // Update product (in real app, update in database)
        $updatedProduct = [
            'id' => $productId,
            'name' => isset($data->name) ? trim($data->name) : 'Updated Product',
            'description' => isset($data->description) ? trim($data->description) : 'Updated description',
            'price' => isset($data->price) ? floatval($data->price) : 0,
            'category' => isset($data->category) ? trim($data->category) : 'General',
            'stock' => isset($data->stock) ? intval($data->stock) : 0,
            'image' => 'https://via.placeholder.com/150x150',
            'created_at' => date('Y-m-d H:i:s')
        ];
        
        sendResponse(true, 'Product updated successfully', ['product' => $updatedProduct]);
        break;
        
    case 'DELETE':
        // Delete product
        $data = json_decode(file_get_contents("php://input"));
        
        if (!$data || !isset($data->id)) {
            sendError('Product ID is required');
        }
        
        $productId = (int)$data->id;
        
        // Check if product exists in mock data
        $productExists = false;
        foreach ($mockProducts as $product) {
            if ($product['id'] === $productId) {
                $productExists = true;
                break;
            }
        }
        
        if (!$productExists) {
            sendError('Product not found');
        }
        
        // Delete product (in real app, delete from database)
        sendResponse(true, 'Product deleted successfully');
        break;
        
    default:
        sendError('Method not allowed', 405);
        break;
}

// Helper function to send success response
function sendResponse($success, $message, $data = null) {
    $response = [
        'success' => $success,
        'message' => $message
    ];
    
    if ($data !== null) {
        $response['data'] = $data;
    }
    
    echo json_encode($response);
}

// Helper function to send error response
function sendError($message, $statusCode = 400) {
    http_response_code($statusCode);
    sendResponse(false, $message);
}

?>
