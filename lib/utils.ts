export const formatCurrency = (amount: number, currency: string = 'NGN'): string => {
  // Hardcode ₦ symbol for Naira regardless of locale
  if (currency === 'NGN') {
    return `₦${amount.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, '$1,')}`;
  }
  
  return new Intl.NumberFormat(undefined, {
    style: 'currency',
    currency,
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }).format(amount);
};