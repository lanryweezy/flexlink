import { Account, Transaction, KnowledgeBase } from './types';

export const INITIAL_ACCOUNTS: Account[] = [
  {
    id: 'opay1',
    name: 'Opay',
    logo: 'https://seeklogo.com/images/O/opay-logo-8365245FE7-seeklogo.com.png',
    balance: 150234.56,
    type: 'Savings',
    accountName: 'Babatunde Adebayo',
    accountNumber: '9012345678',
    cardNumber: '**** **** **** 1234',
    cardStatus: 'active',
    brandColor: '#1EC77F',
    savingsGoals: [
        {
            id: 'goal1',
            name: 'New Laptop',
            emoji: '💻',
            targetAmount: 750000,
            currentAmount: 250000,
            createdAt: new Date().toISOString(),
            status: 'active',
        }
    ]
  },
  {
    id: 'kuda1',
    name: 'Kuda Bank',
    logo: 'https://kuda.com/static/kuda-symbol-221FA82664.svg',
    balance: 75890.12,
    type: 'Savings',
    accountName: 'Babatunde Adebayo',
    accountNumber: '8123456789',
    cardNumber: '**** **** **** 5678',
    cardStatus: 'active',
    brandColor: '#40196D',
  },
   {
    id: 'gtb1',
    name: 'GTBank',
    logo: 'https://www.gtbank.com/nigeria/sites/default/files/2022-03/gtbank-logo.png',
    balance: 450000.00,
    type: 'Current',
    accountName: 'Babatunde Adebayo',
    accountNumber: '0123456789',
    cardNumber: '**** **** **** 9012',
    cardStatus: 'active',
    brandColor: '#F7941D',
  },
];

export const INITIAL_TRANSACTIONS: Transaction[] = [
  {
    id: 'txn1',
    type: 'credit',
    amount: 50000,
    date: '2024-07-20T10:00:00Z',
    description: 'Salary',
    status: 'completed',
    to: 'Opay',
  },
  {
    id: 'txn2',
    type: 'debit',
    amount: 2500,
    date: '2024-07-21T14:30:00Z',
    description: 'Netflix Subscription',
    status: 'completed',
    from: 'Kuda Bank',
  },
  {
    id: 'txn3',
    type: 'debit',
    amount: 15000,
    date: '2024-07-22T09:15:00Z',
    description: 'Jumia Order',
    status: 'completed',
    from: 'GTBank',
  },
  {
    id: 'txn4',
    type: 'credit',
    amount: 10000,
    date: '2024-07-22T18:00:00Z',
    description: 'Refund from Jumia',
    status: 'completed',
    to: 'GTBank',
  },
];

export const INITIAL_KNOWLEDGE_BASE: KnowledgeBase = [
    {
        id: 'knowledge_1',
        type: 'recipient_alias',
        name: 'Landlord',
        value: {
            accountNumber: '0012345678',
            bankName: 'First Bank',
        },
        createdAt: new Date().toISOString(),
    }
];

export const ALL_NIGERIAN_BANKS = [
    { name: 'Access Bank', logo: 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Access_Bank_Plc_Logo.svg/2560px-Access_Bank_Plc_Logo.svg.png', brandColor: '#004F9F' },
    { name: 'Fidelity Bank', logo: 'https://www.fidelitybank.ng/wp-content/uploads/2022/10/FB-LOGO-ASSET-01-2.png', brandColor: '#00953A' },
    { name: 'First Bank', logo: 'https://www.firstbanknigeria.com/wp-content/uploads/2021/11/logo.png', brandColor: '#0033A0' },
    { name: 'FCMB', logo: 'https://www.fcmb.com/img/logo.png', brandColor: '#5C2D91' },
    { name: 'GTBank', logo: 'https://www.gtbank.com/nigeria/sites/default/files/2022-03/gtbank-logo.png', brandColor: '#F7941D' },
    { name: 'Keystone Bank', logo: 'https://www.keystonebankng.com/wp-content/uploads/2022/09/keystone-bank-logo-1.png', brandColor: '#008383' },
    { name: 'Polaris Bank', logo: 'https://www.polarisbanklimited.com/wp-content/uploads/2022/08/Polaris-Bank-Logo-New.png', brandColor: '#00ADEF' },
    { name: 'Stanbic IBTC', logo: 'https://www.stanbicibtc.com/static/images/logo-normal.png', brandColor: '#0033A1' },
    { name: 'Sterling Bank', logo: 'https://sterling.ng/wp-content/uploads/2022/04/logo.png', brandColor: '#ED1C24' },
    { name: 'UBA', logo: 'https://www.ubagroup.com/wp-content/uploads/2018/10/UBA-logo.png', brandColor: '#D62027' },
    { name: 'Union Bank', logo: 'https://www.unionbankng.com/wp-content/uploads/2022/05/logo-retina.png', brandColor: '#0050A0' },
    { name: 'Wema Bank', logo: 'https://www.wemabank.com/assets/img/logo-md.png', brandColor: '#7E2A7E' },
    { name: 'Zenith Bank', logo: 'https://www.zenithbank.com/media/1003/zenith-bank-logo.png', brandColor: '#E31B23' },
    { name: 'Opay', logo: 'https://seeklogo.com/images/O/opay-logo-8365245FE7-seeklogo.com.png', brandColor: '#1EC77F' },
    { name: 'Kuda Bank', logo: 'https://kuda.com/static/kuda-symbol-221FA82664.svg', brandColor: '#40196D' },
    { name: 'PalmPay', logo: 'https://d1f6c1t6et15g.cloudfront.net/images/palmpay-logo.png', brandColor: '#18C47A' },
];

export const AUTOMATION_COMMANDS = [
    {
        title: 'Weekly Spending Summary',
        description: 'Get a summary of your spending across all accounts for the past 7 days.',
        command: 'Summarize my spending for the last week'
    },
    {
        title: 'Move Money to Savings',
        description: 'Find your highest balance account and move a specified amount to your savings goal.',
        command: 'Move 50k to my "New Laptop" goal'
    },
    {
        title: 'Check for Subscriptions',
        description: 'Identify recurring payments like Netflix, Spotify, etc., from last month.',
        command: 'What were my recurring subscriptions last month?'
    },
    {
        title: 'Low Balance Alert',
        description: 'Ask the AI to notify you when any account drops below a certain balance.',
        command: 'Tell me when my Kuda account balance is below 10000'
    },
];