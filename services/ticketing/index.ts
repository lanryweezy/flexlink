// Export all ticketing services from a single entry point

// Transportation services
export * from './transportation';

// Movie ticket services
export * from './movies';

// Concert ticket services
export * from './concerts';

// Common types
export interface CustomerInfo {
  name: string;
  email: string;
  phone: string;
}

export interface PaymentInfo {
  cardNumber: string;
  expiryDate: string;
  cvv: string;
}

// Email service
export interface EmailService {
  sendEmail: (to: string, subject: string, content: string) => Promise<{ success: boolean, message: string }>;
}

// Mock email service implementation
export const emailService: EmailService = {
  sendEmail: async (to: string, subject: string, content: string) => {
    console.log(`Sending email to ${to} with subject "${subject}":\n${content}`);
    return { success: true, message: 'Email sent successfully' };
  }
};
