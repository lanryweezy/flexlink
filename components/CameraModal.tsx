import React, { useState, useRef, useEffect, useCallback } from 'react';
import { XMarkIcon, CameraIcon } from './icons';
import { useTranslation } from '../lib/i18n';

interface CameraModalProps {
    onClose: () => void;
    onCapture: (imageData: string) => void;
}

const CameraModal: React.FC<CameraModalProps> = ({ onClose, onCapture }) => {
    const { t } = useTranslation();
    const videoRef = useRef<HTMLVideoElement>(null);
    const canvasRef = useRef<HTMLCanvasElement>(null);
    const [stream, setStream] = useState<MediaStream | null>(null);
    const [error, setError] = useState<string | null>(null);
    const [previewImage, setPreviewImage] = useState<string | null>(null);

    const startCamera = useCallback(async () => {
        try {
            const mediaStream = await navigator.mediaDevices.getUserMedia({ 
                video: { facingMode: 'environment' } 
            });
            setStream(mediaStream);
            if (videoRef.current) {
                videoRef.current.srcObject = mediaStream;
            }
        } catch (err) {
            console.error("Camera access denied:", err);
            setError(t('cameraError'));
        }
    }, [t]);

    const stopCamera = useCallback(() => {
        if (stream) {
            stream.getTracks().forEach(track => track.stop());
            setStream(null);
        }
    }, [stream]);

    useEffect(() => {
        startCamera();
        return () => {
            stopCamera();
        };
    }, [startCamera, stopCamera]);

    const handleCapture = () => {
        if (videoRef.current && canvasRef.current) {
            const video = videoRef.current;
            const canvas = canvasRef.current;
            canvas.width = video.videoWidth;
            canvas.height = video.videoHeight;
            const context = canvas.getContext('2d');
            if (context) {
                context.drawImage(video, 0, 0, canvas.width, canvas.height);
                const imageDataUrl = canvas.toDataURL('image/jpeg');
                setPreviewImage(imageDataUrl);
                stopCamera();
            }
        }
    };
    
    const handleUsePhoto = () => {
        if (previewImage) {
            onCapture(previewImage);
        }
    };

    const handleRetake = () => {
        setPreviewImage(null);
        setError(null);
        startCamera();
    };


    return (
        <div className="fixed inset-0 bg-gray-900 z-50 flex flex-col justify-center items-center animate-fade-in">
             <header className="absolute top-0 left-0 right-0 flex justify-end p-4 bg-gradient-to-b from-black/50 to-transparent z-10">
                <button onClick={onClose} className="p-2 rounded-full bg-black/30 hover:bg-black/50 backdrop-blur-sm">
                    <XMarkIcon className="w-8 h-8 text-white" />
                </button>
            </header>
            
            <main className="w-full h-full flex justify-center items-center">
                 {error && <p className="text-red-400 text-center p-4">{error}</p>}
                
                {!previewImage ? (
                    <video ref={videoRef} autoPlay playsInline className="w-full h-full object-cover" />
                ) : (
                    <img src={previewImage} alt="Capture preview" className="w-full h-full object-contain" />
                )}
                
                <canvas ref={canvasRef} className="hidden" />
            </main>

            <footer className="absolute bottom-0 left-0 right-0 flex justify-center p-6 bg-gradient-to-t from-black/60 to-transparent">
                {!previewImage ? (
                     <button 
                        onClick={handleCapture}
                        className="w-20 h-20 rounded-full bg-white/20 flex items-center justify-center border-2 border-white/50 hover:border-cyan-400 backdrop-blur-md transition group"
                        aria-label={t('takePicture')}
                    >
                         <div className="w-16 h-16 rounded-full bg-white group-hover:bg-cyan-300 transition-colors"></div>
                    </button>
                ) : (
                    <div className="flex items-center space-x-8">
                        <button onClick={handleRetake} className="text-white font-semibold text-lg hover:text-gray-300 transition-colors">
                            {t('retake')}
                        </button>
                        <button 
                            onClick={handleUsePhoto} 
                            className="px-8 py-3 bg-gradient-to-r from-cyan-500 to-blue-600 text-white font-bold text-lg rounded-full hover:shadow-lg hover:shadow-cyan-500/30 transition-all"
                        >
                            {t('usePhoto')}
                        </button>
                    </div>
                )}
            </footer>
             <style dangerouslySetInnerHTML={{__html: `
                @keyframes fade-in { from { opacity: 0; } to { opacity: 1; } }
                .animate-fade-in { animation: fade-in 0.3s ease-out; }
            `}} />
        </div>
    );
};

export default CameraModal;