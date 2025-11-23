const http = require('http');
const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: '.env' });

const PORT = 8080;

const mimeTypes = {
    '.html': 'text/html',
    '.js': 'text/javascript',
    '.css': 'text/css',
    '.json': 'application/json',
    '.png': 'image/png',
    '.jpg': 'image/jpg',
    '.gif': 'image/gif',
    '.svg': 'image/svg+xml',
    '.ico': 'image/x-icon'
};

const server = http.createServer((req, res) => {
    // CORS headers
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

    if (req.method === 'OPTIONS') {
        res.writeHead(200);
        res.end();
        return;
    }

    // API endpoint to get environment variables
    if (req.url === '/api/config' && req.method === 'GET') {
        const config = {
            VERIFIER_ADDRESS: process.env.VERIFIER_ADDRESS,
            LISK_SEPOLIA_RPC_URL: process.env.LISK_SEPOLIA_RPC_URL,
            LISK_SEPOLIA_CHAIN_ID: process.env.LISK_SEPOLIA_CHAIN_ID,
            PRIVATE_KEY: process.env.PRIVATE_KEY
        };
        
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(config));
        return;
    }

    // Serve static files
    let filePath = '.' + req.url;
    if (filePath === './') {
        filePath = './index.html';
    }

    const extname = String(path.extname(filePath)).toLowerCase();
    const contentType = mimeTypes[extname] || 'application/octet-stream';

    fs.readFile(filePath, (error, content) => {
        if (error) {
            if (error.code === 'ENOENT') {
                res.writeHead(404, { 'Content-Type': 'text/html' });
                res.end('<h1>404 - File Not Found</h1>', 'utf-8');
            } else {
                res.writeHead(500);
                res.end('Server Error: ' + error.code);
            }
        } else {
            res.writeHead(200, { 'Content-Type': contentType });
            res.end(content, 'utf-8');
        }
    });
});

server.listen(PORT, () => {
    console.log(`Server running at http://localhost:${PORT}/`);
    console.log('Environment loaded:');
    console.log('  VERIFIER_ADDRESS:', process.env.VERIFIER_ADDRESS);
    console.log('  RPC_URL:', process.env.LISK_SEPOLIA_RPC_URL);
});
