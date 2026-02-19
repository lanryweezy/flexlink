// Animation variants for use with framer-motion
export const fadeIn = {
  initial: { opacity: 0 },
  animate: { opacity: 1 },
  exit: { opacity: 0 },
  transition: { duration: 0.3 }
};

export const slideUp = {
  initial: { opacity: 0, y: 20 },
  animate: { opacity: 1, y: 0 },
  exit: { opacity: 0, y: 20 },
  transition: { type: "spring", stiffness: 300, damping: 30 }
};

export const slideDown = {
  initial: { opacity: 0, y: -20 },
  animate: { opacity: 1, y: 0 },
  exit: { opacity: 0, y: -20 },
  transition: { type: "spring", stiffness: 300, damping: 30 }
};

export const scale = {
  initial: { opacity: 0, scale: 0.95 },
  animate: { opacity: 1, scale: 1 },
  exit: { opacity: 0, scale: 0.95 },
  transition: { type: "spring", stiffness: 400, damping: 25 }
};

export const staggerChildren = {
  animate: {
    transition: {
      staggerChildren: 0.07
    }
  }
};

// CSS Transition helper functions
export const getTransitionStyles = (duration = 300, easing = 'cubic-bezier(0.4, 0, 0.2, 1)') => {
  return {
    transition: `all ${duration}ms ${easing}`
  };
};

// Utility for applying animations based on conditions
export const getAnimationClass = (condition: boolean, trueClass: string, falseClass = '') => {
  return condition ? trueClass : falseClass;
};

// Create spring-like motion on hover
export const springyHover = {
  rest: { scale: 1 },
  hover: { 
    scale: 1.05,
    transition: {
      type: "spring",
      stiffness: 400,
      damping: 10
    }
  }
};

// Add a subtle bounce effect
export const bounce = {
  initial: { y: 0 },
  animate: { 
    y: -10,
    transition: {
      yoyo: Infinity,
      duration: 0.8,
      ease: "easeInOut"
    }
  }
};

// Define button click animation
export const buttonTap = {
  tap: { scale: 0.97 }
};

// Smooth list item entrance animations
export const listItemEnter = (index: number) => ({
  initial: { opacity: 0, x: -20 },
  animate: { 
    opacity: 1, 
    x: 0,
    transition: { 
      delay: index * 0.05,
      duration: 0.3
    }
  },
  exit: { 
    opacity: 0, 
    x: -20,
    transition: { 
      duration: 0.2
    }
  }
});
