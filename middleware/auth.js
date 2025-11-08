import { clerkClient } from '@clerk/clerk-sdk-node';

export const clerkAuth = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        status: 'error',
        message: 'No authorization token provided'
      });
    }

    const token = authHeader.substring(7);
    
    // Verify JWT using Clerk
    const configuredAudience = process.env.CLERK_JWT_AUDIENCE
      ?.split(',')
      .map((aud) => aud.trim())
      .filter(Boolean);

    const verifyOptions = configuredAudience && configuredAudience.length > 0
      ? { audience: configuredAudience }
      : undefined;

    const verified = await clerkClient.verifyToken(token, verifyOptions);

    if (!verified) {
      return res.status(401).json({
        status: 'error',
        message: 'Invalid or expired token'
      });
    }

    // Attach user info to request
    req.userId = verified.sub;
    req.sessionId = verified.sid ?? verified.session_id ?? null;
    req.tokenClaims = verified;
    
    next();
  } catch (error) {
    console.error('Auth error:', error);
    res.status(401).json({
      status: 'error',
      message: 'Authentication failed'
    });
  }
};

export default { clerkAuth };
