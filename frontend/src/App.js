```
import React, { useState, useEffect } from 'react';
import { ethers } from 'ethers';
import Navbar from './components/Navbar';
import RegulatorDashboard from './components/RegulatorDashboard';
import IdentityManager from './components/IdentityManager';
import './App.css';

function App() {
  const [account, setAccount] = useState(null);
  const [signer, setSigner] = useState(null);
  const [tier1Data, setTier1Data] = useState(null);

  // Connect Wallet
  const connectWallet = async () => {
    if (window.ethereum) {
      try {
        const provider = new ethers.BrowserProvider(window.ethereum);
        const signer = await provider.getSigner();
        setSigner(signer);
        setAccount(await signer.getAddress());
      } catch (error) {
        console.error("Connection failed:", error);
      }
    } else {
      alert("Please install MetaMask!");
    }
  };

  // Fetch Tier 1 Data from Backend
  useEffect(() => {
    const fetchData = async () => {
      try {
        const res = await fetch('http://localhost:5000/api/regulator/tier1');
        const json = await res.json();
        if (json.status === 'success') {
          setTier1Data(json.data);
        }
      } catch (error) {
        console.error("Backend API Error:", error);
      }
    };

    fetchData();
  }, []);

  return (
    <div className="min-h-screen bg-gray-900 text-white font-sans">
      <Navbar account={account} />
      
      <main className="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
        {/* Header Section */}
        <div className="px-4 py-6 sm:px-0 flex justify-between items-center bg-gray-800 rounded-lg mx-6 mt-4 shadow-lg border border-gray-700">
          <div>
             <h1 className="text-3xl font-bold text-white leading-tight">CVM / BACEN Portal</h1>
             <p className="text-gray-400 mt-1">Unified Structured Finance Protocol Monitor</p>
          </div>
          {!account && (
            <button 
              onClick={connectWallet}
              className="bg-blue-600 hover:bg-blue-700 text-white font-bold py-2 px-6 rounded-lg transition-transform transform hover:scale-105"
            >
              Connect Regulator Wallet
            </button>
          )}
        </div>

        {/* Dashboard Components */}
        <RegulatorDashboard data={tier1Data} />
        
        {/* Action Panel (Requires Login) */}
        {account ? (
          <IdentityManager signer={signer} />
        ) : (
          <div className="mx-6 p-6 mt-4 text-center text-gray-500 border border-dashed border-gray-700 rounded-lg">
            Connect wallet to manage identities and compliance rules.
          </div>
        )}
      </main>
    </div>
  );
}

export default App;
```