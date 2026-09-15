import React, { useEffect, useRef } from 'react';
import L from 'leaflet';

export interface LocationMapItem {
  id: string;
  name: string;
  latitude: number;
  longitude: number;
  subtitle?: string;
  category?: string;
}

interface LocationMapProps {
  items: LocationMapItem[];
  center?: [number, number];
  zoom?: number;
  height?: string;
  onSelectMarker?: (item: LocationMapItem) => void;
}

export const LocationMap: React.FC<LocationMapProps> = ({
  items,
  center = [26.892, 75.805],
  zoom = 12,
  height = '400px',
  onSelectMarker,
}) => {
  const mapContainerRef = useRef<HTMLDivElement>(null);
  const mapInstanceRef = useRef<L.Map | null>(null);

  useEffect(() => {
    if (!mapContainerRef.current) return;

    if (!mapInstanceRef.current) {
      const map = L.map(mapContainerRef.current).setView(center, zoom);

      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
      }).addTo(map);

      mapInstanceRef.current = map;
    }

    const map = mapInstanceRef.current;

    map.eachLayer((layer) => {
      if (layer instanceof L.Marker) {
        map.removeLayer(layer);
      }
    });

    if (items.length > 0) {
      const bounds = L.latLngBounds([]);

      items.forEach((item) => {
        if (item.latitude && item.longitude) {
          const marker = L.marker([item.latitude, item.longitude]).addTo(map);

          marker.bindPopup(`
            <div style="color: #0f172a; font-family: sans-serif; font-size: 13px;">
              <strong style="font-size: 14px; color: #2563eb;">${item.name}</strong>
              ${item.subtitle ? `<br/><span style="color: #64748b;">${item.subtitle}</span>` : ''}
              ${item.category ? `<br/><span style="display:inline-block; margin-top:4px; padding:2px 6px; background:#e0e7ff; color:#3730a3; border-radius:4px; font-size:11px;">${item.category}</span>` : ''}
            </div>
          `);

          marker.on('click', () => {
            if (onSelectMarker) onSelectMarker(item);
          });

          bounds.extend([item.latitude, item.longitude]);
        }
      });

      if (bounds.isValid()) {
        map.fitBounds(bounds, { padding: [30, 30] });
      }
    } else {
      map.setView(center, zoom);
    }
  }, [items, center, zoom]);

  return (
    <div className="relative w-full rounded-xl overflow-hidden border border-slate-800 shadow-md">
      <div ref={mapContainerRef} style={{ height, width: '100%' }} />
    </div>
  );
};
