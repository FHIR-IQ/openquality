declare module '@lhncbc/ucum-lhc' {
  interface UcumUtils {
    convertUnitTo(from: string, value: number, to: string): { status: string; toVal: number | null; msg?: string[] }
    validateUnitString(unit: string): { status: string; msg?: string[] }
  }
  const ucum: { UcumLhcUtils: { getInstance(): UcumUtils } }
  export default ucum
}
