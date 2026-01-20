import React from 'react';

const RegulatorDashboard = ({ data }) => {
    if (!data) return <div className="p-4 text-gray-400">Loading Tier 1 Data...</div>;

    return (
        <div className="p-6">
            <h2 className="text-2xl font-bold text-white mb-6">Tier 1: Systemic Risk Monitor</h2>

            <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
                <div className="bg-gray-800 p-4 rounded-lg border border-gray-700">
                    <p className="text-gray-400 text-sm">Total Value Locked</p>
                    <p className="text-2xl text-white font-mono mt-1">${parseInt(data.systemicRiskMetrics?.totalValueLocked).toLocaleString()}</p>
                </div>
                <div className="bg-gray-800 p-4 rounded-lg border border-gray-700">
                    <p className="text-gray-400 text-sm">Active Participants</p>
                    <p className="text-2xl text-white font-mono mt-1">{data.systemicRiskMetrics?.activeParticipants}</p>
                </div>
                <div className="bg-gray-800 p-4 rounded-lg border border-gray-700">
                    <p className="text-gray-400 text-sm">Volatility Index</p>
                    <p className="text-2xl text-yellow-400 font-mono mt-1">{data.systemicRiskMetrics?.volatilityIndex}</p>
                </div>
                <div className="bg-gray-800 p-4 rounded-lg border border-gray-700">
                    <p className="text-gray-400 text-sm">Compliance Score</p>
                    <p className="text-2xl text-green-400 font-mono mt-1">{data.systemicRiskMetrics?.complianceScore}%</p>
                </div>
            </div>

            <h3 className="text-xl font-bold text-white mb-4">Aggregated Positions</h3>
            <div className="bg-gray-800 rounded-lg overflow-hidden border border-gray-700">
                <table className="min-w-full divide-y divide-gray-700">
                    <thead className="bg-gray-900">
                        <tr>
                            <th className="px-6 py-3 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Asset</th>
                            <th className="px-6 py-3 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Total Exposure</th>
                            <th className="px-6 py-3 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Risk Weight</th>
                        </tr>
                    </thead>
                    <tbody className="divide-y divide-gray-700">
                        {data.aggregatedPositions?.map((pos, idx) => (
                            <tr key={idx}>
                                <td className="px-6 py-4 whitespace-nowrap text-white font-medium">{pos.asset}</td>
                                <td className="px-6 py-4 whitespace-nowrap text-gray-300 font-mono">{parseInt(pos.totalExposure).toLocaleString()}</td>
                                <td className="px-6 py-4 whitespace-nowrap text-gray-300">{pos.riskWeight}</td>
                            </tr>
                        ))}
                    </tbody>
                </table>
            </div>

            <div className="mt-4 text-xs text-gray-500 font-mono">
                Last ZK Proof: {data.zkProof}
            </div>
        </div>
    );
};

export default RegulatorDashboard;
