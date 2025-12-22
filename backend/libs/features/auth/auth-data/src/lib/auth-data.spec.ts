import { authData } from './auth-data';

describe('authData', () => {
  it('should work', () => {
    expect(authData()).toEqual('auth-data');
  });
});
