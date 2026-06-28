import { getServerPort } from './server-config';

describe('getServerPort', () => {
  const originalPort = process.env.PORT;

  afterEach(() => {
    if (originalPort === undefined) {
      delete process.env.PORT;
    } else {
      process.env.PORT = originalPort;
    }
  });

  it('uses the configured PORT when it is a valid number', () => {
    process.env.PORT = '3100';

    expect(getServerPort()).toBe(3100);
  });

  it('defaults to 3000 when PORT is missing', () => {
    delete process.env.PORT;

    expect(getServerPort()).toBe(3000);
  });

  it('defaults to 3000 when PORT is invalid', () => {
    process.env.PORT = 'not-a-number';

    expect(getServerPort()).toBe(3000);
  });
});
