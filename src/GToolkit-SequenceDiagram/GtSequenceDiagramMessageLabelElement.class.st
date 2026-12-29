Class {
	#name : #GtSequenceDiagramMessageLabelElement,
	#superclass : #BrHorizontalPane,
	#instVars : [
		'label',
		'intermediary',
		'intermediaryBadge'
	],
	#category : #'GToolkit-SequenceDiagram-UI'
}

{ #category : #styling }
GtSequenceDiagramMessageLabelElement >> foreground: aPaint [
	label aptitude foreground: aPaint
]

{ #category : #initialization }
GtSequenceDiagramMessageLabelElement >> initialize [
	super initialize.
	self
		fitContent;
		alignCenterLeft;
		cellSpacing: 4;
		zIndex: GtSequenceDiagramUtility labelZIndex.
	label := GtSequenceDiagramUtility newMessageLabel
			margin: BlInsets empty;
			yourself.
	self addChild: label
]

{ #category : #accessing }
GtSequenceDiagramMessageLabelElement >> intermediary: anObject [
	intermediary := anObject.
	intermediary
		ifNil: [ intermediaryBadge
				ifNotNil: [ self removeChild: intermediaryBadge.
					intermediaryBadge := nil ] ]
		ifNotNil: [ intermediaryBadge
				ifNil: [ intermediaryBadge := self newIntermediaryBadge.
					self addChild: intermediaryBadge at: 1 ] ]
]

{ #category : #'private - instance creation' }
GtSequenceDiagramMessageLabelElement >> newIntermediaryBadge [
	^ BrButton new
		id: #sequenceDiagramIntermediaryBadge;
		beTinySize;
		label: 'Inspect intermediary';
		icon: BrGlamorousVectorIcons dots;
		aptitude: BrGlamorousFadedButtonExteriourAptitude new
				+ BrGlamorousButtonRectangularAptitude new
				+ BrGlamorousButtonIconAptitude new
				+ BrGlamorousButtonWithLabelTooltipAptitude2 new;
		action: [ :aButton | aButton phlow spawnObject: intermediary ];
		yourself
]

{ #category : #accessing }
GtSequenceDiagramMessageLabelElement >> text [
	^ label text
]

{ #category : #accessing }
GtSequenceDiagramMessageLabelElement >> text: aText [
	label text: aText
]
