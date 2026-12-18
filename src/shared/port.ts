import { createSocket, SocketType } from "node:dgram";

/** How many ports after the requested one are tried before giving up. */
const MAX_ATTEMPTS = 20;

/** Resolves true if a UDP socket of this type can bind the port, then releases it. */
function canBind(type: SocketType, address: string, port: number): Promise<boolean> {
    return new Promise(resolve => {
        const socket = createSocket({ type, reuseAddr: false });
        socket.once("error", () => {
            socket.close();
            resolve(false);
        });
        socket.bind({ port, address, exclusive: true }, () => socket.close(() => resolve(true)));
    });
}

/** matter.js binds the port on both IPv6 (::) and IPv4 (0.0.0.0), so both must be free. */
async function isUdpPortFree(port: number) {
    return (await canBind("udp6", "::", port)) && (await canBind("udp4", "0.0.0.0", port));
}

/**
 * Returns the requested Matter port, or the next free one when another program already uses it.
 * Changing the port is safe: controllers find the node's port through mDNS.
 */
export async function findFreeMatterPort(requested: number) {
    for (let port = requested; port < requested + MAX_ATTEMPTS && port <= 65535; port++) {
        if (await isUdpPortFree(port)) {
            if (port !== requested) console.warn(`Matter port ${requested} is in use, using ${port} instead.`);
            return port;
        }
    }
    console.error(
        `Matter ports ${requested} to ${requested + MAX_ATTEMPTS - 1} are all in use. ` +
        `Set MATTER_PORT (or the app's matter_port option) to a free UDP port.`,
    );
    process.exit(1);
}
