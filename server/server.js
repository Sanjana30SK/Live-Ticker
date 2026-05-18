const WebSocket = require('ws');

const PORT = 8080;
const wss = new WebSocket.Server({ port: PORT });

let clients = [];

wss.on('connection', (ws) => {
    clients.push(ws);
    console.log(`Device connected! Total: ${clients.length}`);

    ws.on('message', (message) => {
        const msg = message.toString();
        console.log(`Received: ${msg}`);
        clients.forEach((client) => {
            if (client !== ws && client.readyState === WebSocket.OPEN) {
                client.send(msg);
                console.log(`Forwarded: ${msg}`);
            }
        });
    });

    ws.on('close', () => {
        clients = clients.filter((c) => c !== ws);
        console.log(`Device disconnected. Total: ${clients.length}`);
    });
});

console.log('=================================');
console.log(`DEX WebSocket Server started!`);
console.log(`Listening on port ${PORT}`);
console.log('Waiting for Android & Windows apps...');
console.log('=================================');