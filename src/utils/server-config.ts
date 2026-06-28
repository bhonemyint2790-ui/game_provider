export function getServerPort(): number {
  const configuredPort = Number(process.env.PORT ?? '3000');

  if (!Number.isInteger(configuredPort) || configuredPort <= 0) {
    return 3000;
  }

  return configuredPort;
}
