// libs/core/core-application/src/lib/usecase/use-case.protocol.ts
export interface UseCaseProtocol<Input, Output> {
  execute(input: Input): Promise<Output>;
}

// Cho use case không có input
export type EmptyInput = void;

// Cho use case không trả dữ liệu (chỉ side-effect)
export type VoidOutput = void;