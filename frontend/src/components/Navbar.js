import React from 'react';

const Navbar = ({ account }) => {
    return (
        <nav className="bg-gray-900 border-b border-gray-800">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
                <div className="flex items-center justify-between h-16">
                    <div className="flex items-center">
                        <div className="flex-shrink-0">
                            <span className="text-xl font-bold text-green-500">USFP Portal</span>
                        </div>
                        <div className="hidden md:block">
                            <div className="ml-10 flex items-baseline space-x-4">
                                <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md text-sm font-medium">Dashboard CVM</a>
                                <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md text-sm font-medium">Compliance</a>
                                <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md text-sm font-medium">Market Data</a>
                            </div>
                        </div>
                    </div>
                    <div>
                        {account ? (
                            <span className="text-sm text-green-400 bg-gray-800 px-3 py-1 rounded-full border border-green-900">
                                {account.slice(0, 6)}...{account.slice(-4)}
                            </span>
                        ) : (
                            <span className="text-sm text-gray-500">Not Connected</span>
                        )}
                    </div>
                </div>
            </div>
        </nav>
    );
};

export default Navbar;
