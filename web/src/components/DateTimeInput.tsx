import dayjs from "dayjs";
import React from "react";
import toast from "react-hot-toast";
import { cn } from "@/lib/utils";

// must be compatible with JS Date.parse(), we use ISO 8601 (almost)
const DATE_TIME_FORMAT = "YYYY-MM-DD HH:mm:ss";
// datetime-local input requires format: YYYY-MM-DDTHH:mm
const DATETIME_LOCAL_FORMAT = "YYYY-MM-DDTHH:mm";

// convert Date to datetime string for display.
const formatDate = (date: Date): string => {
  return dayjs(date).format(DATE_TIME_FORMAT);
};

// convert Date to datetime-local input format.
const formatDateForInput = (date: Date): string => {
  return dayjs(date).format(DATETIME_LOCAL_FORMAT);
};

interface Props {
  value: Date;
  onChange: (date: Date) => void;
}

const DateTimeInput: React.FC<Props> = ({ value, onChange }) => {
  const [inputValue, setInputValue] = React.useState(formatDateForInput(value));

  React.useEffect(() => {
    setInputValue(formatDateForInput(value));
  }, [value]);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const newValue = e.target.value;
    setInputValue(newValue);
    if (newValue) {
      // note: inputValue from datetime-local is in format YYYY-MM-DDTHH:mm
      const date = dayjs(newValue).toDate();
      // Check if the date is valid.
      if (!isNaN(date.getTime())) {
        onChange(date);
      }
    }
  };

  const handleBlur = (e: React.FocusEvent<HTMLInputElement>) => {
    const inputValue = e.target.value;
    if (inputValue) {
      const date = dayjs(inputValue).toDate();
      if (!isNaN(date.getTime())) {
        onChange(date);
      } else {
        toast.error("Invalid datetime format");
        setInputValue(formatDateForInput(value));
      }
    } else {
      setInputValue(formatDateForInput(value));
    }
  };

  return (
    <input
      type="datetime-local"
      className={cn(
        "px-2 py-1.5 bg-background rounded text-sm transition-all",
        "border-2 outline-none",
        "focus:border-primary focus:ring-2 focus:ring-primary/20",
        "hover:border-muted-foreground/50",
        "border-primary/50"
      )}
      value={inputValue}
      onChange={handleChange}
      onBlur={handleBlur}
      placeholder={DATE_TIME_FORMAT}
      style={{
        colorScheme: "dark light",
      }}
    />
  );
};

export default DateTimeInput;
