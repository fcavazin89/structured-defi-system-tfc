import React, { useState } from 'react';
import { ethers } from 'ethers';
import IdentityRegistryABI from '../artifacts/IdentityRegistry.json';

// Address from deployment
const REGISTRY_ADDRESS = '0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512';

const IdentityManager = ({ signer }) => {
    const [addressToRegister, setAddressToRegister] = useState('');
    const [status, setStatus] = useState('');

    const registerIdentity = async () => {
        if (!signer || !addressToRegister) return;
        try {
            setStatus('Processing...');
            const contract = new ethers.Contract(REGISTRY_ADDRESS, IdentityRegistryABI.abi, signer);

            // Assume "registerIdentity" is the simple whitelist function for simulation
            // In real code, we might need 'addClaim' or specific topics
            const tx = await contract.registerIdentity(addressToRegister);
            await tx.wait();
            setStatus(`Success! Registered ${addressToRegister}`);
            setAddressToRegister('');
        } catch (err) {
            console.error(err);
            setStatus('Error: ' + (err.reason || err.message));
        }
    };

    return (
        <div className="p-6 border-t border-gray-800">
            <h3 className="text-xl font-bold text-white mb-4">Identity Verification & Whitelist</h3>
            <div className="bg-gray-800 p-6 rounded-lg border border-gray-700 max-w-2xl">
                <label className="block text-sm font-medium text-gray-400 mb-2">
                    Entity Wallet Address
                </label>
                <div className="flex gap-4">
                    <input
                        type="text"
                        className="flex-1 bg-gray-900 border border-gray-600 rounded-md p-2 text-white placeholder-gray-500 focus:outline-none focus:border-green-500"
                        placeholder="0x..."
                        value={addressToRegister}
                        onChange={(e) => setAddressToRegister(e.target.value)}
                    />
                    <button
                        onClick={registerIdentity}
                        disabled={!signer}
                        className="bg-green-600 hover:bg-green-700 text-white font-bold py-2 px-4 rounded-md disabled:opacity-50 transition-colors"
                    >
                        Whitelist Entity
                    </button>
                </div>
                {status && (
                    <p className={`mt-3 text-sm font-mono ${status.includes('Error') ? 'text-red-400' : 'text-green-400'}`}>
                        {status}
                    </p>
                )}
            </div>
        </div>
    );
};

export default IdentityManager;
