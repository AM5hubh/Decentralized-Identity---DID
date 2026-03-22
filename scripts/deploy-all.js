const hre = require("hardhat");

async function logPreflight(deployer) {
  const network = await hre.ethers.provider.getNetwork();
  const balance = await hre.ethers.provider.getBalance(deployer.address);

  console.log("Network:", network.name, network.chainId);
  console.log("Deployer:", deployer.address);
  console.log("Balance (ETH):", hre.ethers.formatEther(balance));
}

async function deploy(name, args = []) {
  console.log(`\nDeploying ${name}...`);
  const Factory = await hre.ethers.getContractFactory(name);
  const contract = await Factory.deploy(...args);
  const tx = contract.deploymentTransaction();
  console.log("  tx:", tx.hash);

  const receipt = await tx.wait();
  const address = await contract.getAddress();

  console.log("  status:", receipt.status);
  console.log("  address:", address);

  return { contract, address, receipt };
}

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  await logPreflight(deployer);

  const userManager = await deploy("UserManager");
  const authorityManager = await deploy("AuthorityManager");
  const certificateManager = await deploy("CertificateManager");

  const facade = await deploy("UserRegistryFacade", [
    userManager.address,
    authorityManager.address,
    certificateManager.address,
  ]);

  const registry = await deploy("UserRegistry");

  console.log("\nDeployment summary:");
  console.log("  UserManager:", userManager.address);
  console.log("  AuthorityManager:", authorityManager.address);
  console.log("  CertificateManager:", certificateManager.address);
  console.log("  UserRegistryFacade:", facade.address);
  console.log("  UserRegistry:", registry.address);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
