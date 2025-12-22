import { userData } from './user-data';

describe('userData', () => {
  it('should work', () => {
    expect(userData()).toEqual('user-data');
  });
});
