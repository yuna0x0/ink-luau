/** The ink compiler and runtime for roblox-ts. */
declare namespace ink {
	/** Format versions understood by this runtime. */
	const Compatibility: {
		/** Check the inkVersion of a compiled story. */
		readonly story: (version: number) => boolean;
		/** Check the inkSaveVersion of a player save. */
		readonly save: (version: number) => boolean;
	};

	type Severity = ErrorType | "Author";

	interface CompilerOptions {
		sourceFilename?: string;
		countAllVisits?: boolean;
		errorHandler?: (message: string, severity: Severity) => void;
		fileHandler?: {
			ResolveInkFilename(name: string): string;
			LoadInkFileContents(filename: string): string;
		};
	}

	interface Compiler {
		/** Throws on failure, or calls errorHandler and returns undefined. */
		Compile(): Story | undefined;
	}

	const Compiler: {
		new (source: string, options?: CompilerOptions): Compiler;
		readonly new: (source: string, options?: CompilerOptions) => Compiler;
	};

	interface TypedNumber {
		readonly inkType: "Int" | "Float";
		readonly value: number;
	}

	function int(value: number): TypedNumber;
	function float(value: number): TypedNumber;

	interface Path {
		readonly components: readonly (string | number)[];
		readonly componentsString: string;
		readonly isRelative: boolean;
	}

	interface InkListItem {
		readonly originName: string;
		readonly itemName: string;
		readonly fullName: string;
		readonly value: number;
	}

	interface OrderedMap<T> {
		readonly keys: readonly string[];
		readonly values: { readonly [name: string]: T | undefined };
	}

	interface Container {
		readonly kind: "Container";
		readonly name?: string;
		readonly parent?: Container;
		readonly content: readonly { readonly kind: string }[];
		readonly namedContent: OrderedMap<Container>;
		readonly visitsShouldBeCounted: boolean;
		readonly turnIndexShouldBeCounted: boolean;
		readonly countingAtStartOnly: boolean;
	}

	interface ListDefinition {
		readonly name: string;
		readonly items: OrderedMap<InkListItem>;
	}

	interface InkList {
		readonly Count: number;
		readonly maxItem?: InkListItem;
		readonly minItem?: InkListItem;
		readonly singleItem?: InkListItem;
		readonly orderedItems: readonly InkListItem[];
		readonly inverse: InkList;
		readonly all: InkList;
		readonly origins?: readonly ListDefinition[];
		readonly originNames?: readonly string[];
		readonly originOfMaxItem?: ListDefinition;

		AddItem(item: InkListItem | string, story?: Story): void;
		RemoveItem(item: InkListItem): void;
		ContainsItem(item: InkListItem): boolean;
		ContainsItemNamed(itemName: string): boolean;
		Contains(other: InkList | string): boolean;
		HasIntersection(other: InkList): boolean;
		Union(other: InkList): InkList;
		Intersect(other: InkList): InkList;
		Without(other: InkList): InkList;
		GreaterThan(other: InkList): boolean;
		GreaterThanOrEquals(other: InkList): boolean;
		LessThan(other: InkList): boolean;
		LessThanOrEquals(other: InkList): boolean;
		MaxAsList(): InkList;
		MinAsList(): InkList;
		ListWithSubRange(min: number | InkList, max: number | InkList): InkList;
		Equals(other: unknown): boolean;
		SetInitialOriginNames(names?: readonly string[]): void;
	}

	const InkList: {
		new (): InkList;
		new (originName: string, story: Story): InkList;
		readonly new: (...args: [] | [originName: string, story: Story]) => InkList;
		readonly FromString: (itemName: string, story: Story) => InkList;
		readonly is: (value: unknown) => value is InkList;
	};

	interface Choice {
		readonly text: string;
		/** One-based. Pass this number directly to ChooseChoiceIndex. */
		readonly index: number;
		readonly tags?: readonly string[];
		readonly sourcePath: string;
		readonly isInvisibleDefault: boolean;
		readonly targetPath: Path;
	}

	type Argument = number | string | boolean | InkList | TypedNumber;
	type Value = number | string | boolean | InkList | Path;
	type FunctionResult = number | string | boolean | InkList | undefined;
	type ErrorType = "Error" | "Warning";
	type ErrorHandler = (message: string, errorType: ErrorType) => void;
	type VariableObserver = (variableName: string, newValue: Value) => void;
	type ExternalFunction<Args extends Value[] = Value[]> = (
		...args: Args
	) => Value | TypedNumber | void;

	interface Flow {
		readonly currentText: string;
		readonly currentTags: readonly string[];
		readonly currentErrors?: readonly string[];
		readonly currentWarnings?: readonly string[];
		readonly currentFlowName: string;
		readonly currentFlowIsDefaultFlow: boolean;
		readonly aliveFlowNames: readonly string[];
	}

	interface StoryState extends Flow {
		readonly currentPathString?: string;
		readonly previousPathString?: string;
		readonly callstackDepth: number;
		readonly currentTurnIndex: number;
		readonly didSafeExit: boolean;
		storySeed: number;
		previousRandom: number;
		onDidLoadState?: () => void;

		/** Serializes the current playthrough. */
		ToJson(): string;
		LoadJson(json: string): void;
		VisitCountAtPathString(path: string): number;
		ForceEnd(): void;
	}

	interface Story extends Flow {
		readonly canContinue: boolean;
		readonly currentChoices: readonly Choice[];
		readonly hasError: boolean;
		readonly hasWarning: boolean;
		readonly globalTags?: readonly string[];
		readonly variablesState: { [name: string]: Value | TypedNumber | undefined };
		readonly asyncContinueComplete: boolean;
		readonly state: StoryState;
		readonly mainContentContainer: Container;
		readonly listDefinitions: {
			readonly names: readonly string[];
			readonly definitions: { readonly [name: string]: ListDefinition | undefined };
			findSingleItemList(name: string): { readonly value: InkList } | undefined;
		};
		allowExternalFunctionFallbacks: boolean;

		onError?: ErrorHandler;
		onDidContinue?: () => void;
		onMakeChoice?: (choice: Choice) => void;
		onEvaluateFunction?: (name: string, args: readonly Argument[]) => void;
		onCompleteEvaluateFunction?: (
			name: string,
			args: readonly Argument[],
			textOutput: string,
			result: FunctionResult,
		) => void;
		onChoosePathString?: (path: string, args: readonly Argument[]) => void;

		Continue(): string;
		ContinueMaximally(): string;
		ContinueAsync(millisecondsLimit: number): void;
		/** Accepts choice.index, starting at 1. */
		ChooseChoiceIndex(index: number): void;
		ChoosePathString(path: string, resetCallstack?: boolean, ...args: Argument[]): void;
		EvaluateFunction(
			name: string,
			...args: Argument[]
		): LuaTuple<[result: FunctionResult, text: string]>;
		HasFunction(name: string): boolean;
		/** Leave lookaheadSafe false for functions with side effects. */
		BindExternalFunction<Args extends Value[]>(
			name: string,
			call: ExternalFunction<Args>,
			lookaheadSafe?: boolean,
		): void;
		UnbindExternalFunction(name: string): void;
		ValidateExternalBindings(): void;
		ObserveVariable(name: string, observer: VariableObserver): void;
		ObserveVariables(names: readonly string[], observer: VariableObserver): void;
		RemoveVariableObserver(observer?: VariableObserver, name?: string): void;
		TagsForContentAtPath(path: string): readonly string[] | undefined;
		SwitchFlow(name: string): void;
		SwitchToDefaultFlow(): void;
		RemoveFlow(name: string): void;
		ResetState(): void;
		ResetCallstack(): void;
		CopyStateForBackgroundThreadSave(): StoryState;
		BackgroundSaveComplete(): void;
		/** Serializes the compiled story. Use state.ToJson() for a save. */
		ToJson(): string;
		BuildStringOfHierarchy(): string;
	}

	const Story: {
		new (json: string): Story;
		readonly new: (json: string) => Story;
	};
}

export = ink;
