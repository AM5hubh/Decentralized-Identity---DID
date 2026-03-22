require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.28",
    settings: {
      optimizer: {
        enabled: true,
        runs: 200,
      },
      viaIR: true
    },
  },
  networks: {
    sepolia: {
      url: `https://sepolia.infura.io/v3/aa503754bf364355aef07032727bb846`,
      accounts: [process.env.PRIVATE_KEY],
    },
  },
  etherscan: {
    apiKey: ``,
  },
};

// require("@nomicfoundation/hardhat-toolbox");
// const fs = require("fs");
// const privateKey = fs.readFileSync("secrete.txt").toString();
// require("dotenv").config();
// /** @type import('hardhat/config').HardhatUserConfig */
// module.exports = {
//   defaultNetwork: "sepolia",
//   networks: {
//     hardhat: {
//       chainId: 4202,
//     },
//  sepolia: {
//       type: "http",
//       url: `https://${process.env.RPC_URL}`,
//       accounts: [process.env.PRIVATE_KEY],
//       chainId: 11155111,
//     },
//     BitTorrent: {
//       url: "https://pre-rpc.bt.io/",
//       accounts: [privateKey],
//       gasPrice: 1000000000,
//     },
//     zkEVMCardonaTestnet: {
//       url: "https://polygon-zkevm-cardona.blockpi.network/v1/rpc/public",
//       accounts: [privateKey],
//       gas: 6000000,
//       gasPrice: 20000000000,
//     },
//     mumbai: {
//       url: "https://rpc-mumbai.maticvigil.com",
//       accounts: [privateKey],
//     },
//     matic: {
//       url: "https://polygon-mumbai.g.alchemy.com/v2/2bGIFu-iEnl9RvAOTe1ddZI2gBnuYQGS",
//       accounts: [privateKey],
//     },
//   },
//   solidity: "0.8.24",
//   allowUnlimitedContractSize: true,
//   throwOnTransactionFailures: true,
//   throwOnCallFailures: true,
//   loggingEnabled: true,
// };
